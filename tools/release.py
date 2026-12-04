"""Confere a tag de entrega e cria o mesmo pacote para Pages e GitHub Release."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
import tomllib
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

VERSION = r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)"


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def verify(tag):
    if not re.fullmatch("v" + VERSION, tag):
        raise ValueError("A tag deve seguir vMAJOR.MINOR.PATCH")
    version = tag[1:]
    ref = f"refs/tags/{tag}"
    if git("cat-file", "-t", ref) != "tag":
        raise ValueError("A release exige uma tag anotada")
    commit = git("rev-parse", ref + "^{commit}")
    if commit != git("rev-parse", "HEAD"):
        raise ValueError("O checkout não corresponde ao commit da tag")
    subprocess.run(["git", "merge-base", "--is-ancestor", commit, "origin/main"], check=True)
    config = tomllib.loads(Path("pyproject.toml").read_text())
    if config["tool"]["commitizen"]["version"] != version:
        raise ValueError("A tag diverge da versão do Commitizen")
    if f'config/version="{version}"' not in Path("project.godot").read_text():
        raise ValueError("A tag diverge da versão do Godot")
    if not Path(f"docs/releases/{tag}.md").is_file():
        raise ValueError("Faltam as notas da release")
    result = {"tag": tag, "version": version, "sha": commit}
    if output := os.environ.get("GITHUB_OUTPUT"):
        with open(output, "a") as stream:
            stream.write("".join(f"{key}={value}\n" for key, value in result.items()))
    print(json.dumps(result))


def package(source, output, version, commit):
    if not re.fullmatch(VERSION, version) or not re.fullmatch(r"[0-9a-f]{40}", commit):
        raise ValueError("Versão ou commit inválido")
    for name in ["index.html", "index.js", "index.wasm", "index.pck", "CREDITS.md"]:
        if not (source / name).is_file():
            raise ValueError(f"Build incompleta: {name}")
    hashes = {}
    for path in sorted(source.rglob("*")):
        if path.is_symlink():
            raise ValueError("O pacote não aceita links simbólicos")
        if path.is_file() and path.name != "release.json":
            hashes[path.relative_to(source).as_posix()] = sha256(path.read_bytes()).hexdigest()
    manifest = {"version": version, "commit": commit, "save_schema": 2, "files": hashes}
    (source / "release.json").write_text(json.dumps(manifest, indent=2) + "\n")
    output.mkdir(parents=True, exist_ok=True)
    archive = output / f"aureon-v{version}-web.zip"
    with ZipFile(archive, "w", compression=ZIP_DEFLATED, compresslevel=9) as target:
        for path in sorted(source.rglob("*")):
            if path.is_file():
                info = ZipInfo(path.relative_to(source).as_posix(), date_time=(1980, 1, 1, 0, 0, 0))
                info.compress_type = ZIP_DEFLATED
                info.external_attr = 0o100644 << 16
                target.writestr(info, path.read_bytes())
    digest = sha256(archive.read_bytes()).hexdigest()
    (output / "SHA256SUMS").write_text(f"{digest}  {archive.name}\n")
    print(json.dumps({"archive": str(archive), "sha256": digest, "files": len(hashes) + 1}))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    check = commands.add_parser("verify")
    check.add_argument("--tag", required=True)
    bundle = commands.add_parser("package")
    bundle.add_argument("--source", type=Path, default=Path("builds/web"))
    bundle.add_argument("--output", type=Path, default=Path("builds/release"))
    bundle.add_argument("--version", required=True)
    bundle.add_argument("--commit", required=True)
    args = parser.parse_args()
    if args.command == "verify":
        verify(args.tag)
    else:
        package(args.source, args.output, args.version, args.commit)


if __name__ == "__main__":
    main()
