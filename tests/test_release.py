"""Protege a identidade da release e a equivalência do pacote com o conteúdo Web."""

from contextlib import chdir, redirect_stdout
from hashlib import sha256
import io
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from tools.release import package, verify


class ReleaseGateTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.cwd = chdir(self.directory.name)
        self.cwd.__enter__()
        self.addCleanup(self.cwd.__exit__, None, None, None)
        self.env = patch.dict("os.environ", {"GITHUB_OUTPUT": ""})
        self.env.start()
        self.addCleanup(self.env.stop)
        self.git("init", "-b", "main")
        self.git("config", "user.name", "Aureon test")
        self.git("config", "user.email", "test@localhost")
        self.git("config", "commit.gpgsign", "false")
        Path("pyproject.toml").write_text('[tool.commitizen]\nversion = "0.3.0"\n')
        Path("project.godot").write_text('config/version="0.3.0"\n')
        Path("docs/releases").mkdir(parents=True)
        Path("docs/releases/v0.3.0.md").write_text("Notas de teste\n")
        self.git("add", ".")
        self.git("commit", "-m", "feat: create fixture")
        self.git("update-ref", "refs/remotes/origin/main", "HEAD")

    def git(self, *args):
        return subprocess.check_output(["git", *args], stderr=subprocess.STDOUT, text=True)

    def tag(self, name="v0.3.0"):
        self.git("tag", "-a", name, "-m", "Release de teste")

    def test_accepts_annotated_main_commit(self):
        self.tag()
        with redirect_stdout(io.StringIO()) as output:
            verify("v0.3.0")
        result = json.loads(output.getvalue())
        self.assertEqual(result["sha"], self.git("rev-parse", "HEAD").strip())
        self.assertEqual(result["version"], "0.3.0")

    def test_rejects_lightweight_tag(self):
        self.git("tag", "v0.3.0")
        with self.assertRaises(ValueError):
            verify("v0.3.0")

    def test_rejects_version_mismatch(self):
        self.tag("v0.4.0")
        with self.assertRaises(ValueError):
            verify("v0.4.0")

    def test_rejects_commit_outside_main(self):
        self.git("checkout", "-b", "feature/test")
        Path("unmerged.txt").write_text("não integrado")
        self.git("add", ".")
        self.git("commit", "-m", "feat: unmerged fixture")
        self.tag()
        with self.assertRaises(subprocess.CalledProcessError):
            verify("v0.3.0")

    def test_rejects_checkout_different_from_tag(self):
        self.tag()
        Path("later.txt").write_text("posterior")
        self.git("add", ".")
        self.git("commit", "-m", "docs: later fixture")
        with self.assertRaises(ValueError):
            verify("v0.3.0")

    def test_rejects_invalid_semver(self):
        for tag in ["v01.3.0", "--help", "v0.3", "v0.3.0;exit"]:
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                verify(tag)


class ReleasePackageTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.source = Path(self.directory.name) / "web"
        self.output = Path(self.directory.name) / "release"
        self.source.mkdir()
        for name in ["index.html", "index.js", "index.wasm", "index.pck", "CREDITS.md"]:
            (self.source / name).write_bytes(name.encode())

    def bundle(self):
        with redirect_stdout(io.StringIO()):
            package(self.source, self.output, "0.3.0", "a" * 40)

    def test_archive_matches_web_manifest_and_is_reproducible(self):
        self.bundle()
        archive = self.output / "aureon-v0.3.0-web.zip"
        original = archive.read_bytes()
        with ZipFile(archive) as contents:
            manifest = json.loads(contents.read("release.json"))
            self.assertEqual(manifest["commit"], "a" * 40)
            for name, digest in manifest["files"].items():
                self.assertEqual(sha256(contents.read(name)).hexdigest(), digest)
                self.assertEqual(contents.read(name), (self.source / name).read_bytes())
        self.bundle()
        self.assertEqual(original, archive.read_bytes())
        self.assertEqual(
            (self.output / "SHA256SUMS").read_text().split()[0], sha256(original).hexdigest()
        )

    def test_rejects_incomplete_build(self):
        (self.source / "index.wasm").unlink()
        with self.assertRaises(ValueError):
            self.bundle()

    def test_rejects_symlink(self):
        (self.source / "linked.js").symlink_to("index.js")
        with self.assertRaises(ValueError):
            self.bundle()


if __name__ == "__main__":
    unittest.main()
