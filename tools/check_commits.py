"""Verifica os intervalos reais do evento; ignora merges e o commit raiz legado."""

import json
import os
import subprocess

with open(os.environ["GITHUB_EVENT_PATH"]) as source:
    event = json.load(source)
if "pull_request" in event:
    base = event["pull_request"]["base"]["sha"]
    head = event["pull_request"]["head"]["sha"]
else:
    base, head = event["before"], event["after"]
if set(head) == {"0"}:
    raise SystemExit(0)
revision = head if set(base) == {"0"} else f"{base}..{head}"
commits = subprocess.check_output(["git", "rev-list", "--no-merges", revision], text=True).split()
for commit in commits:
    parents = subprocess.check_output(
        ["git", "rev-list", "--parents", "-n", "1", commit], text=True
    )
    if len(parents.split()) == 1:
        continue
    message = subprocess.check_output(["git", "show", "-s", "--format=%B", commit], text=True)
    subprocess.run(["cz", "check", "--message", message], check=True)
print(f"Conventional Commits: intervalo {revision} verificado")
