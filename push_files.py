#!/usr/bin/env python3
"""Push all .github-staging files to Rogue-Iteration/.github via GitHub API."""

import base64
import json
import os
import subprocess
import urllib.request

REPO = "Rogue-Iteration/.github"
STAGING = "/Users/simoneichenauer/Development/rogueiteration/.github-staging"
API = f"https://api.github.com/repos/{REPO}/contents"

# Get token from gh CLI
token = subprocess.check_output(["gh", "auth", "token"], text=True).strip()
headers = {
    "Authorization": f"token {token}",
    "Content-Type": "application/json",
    "Accept": "application/vnd.github.v3+json",
}

FILES = [
    ("profile/README.md", "Add organization profile README"),
    ("CONTRIBUTING.md", "Add CONTRIBUTING.md"),
    ("CODE_OF_CONDUCT.md", "Add CODE_OF_CONDUCT.md"),
    ("SECURITY.md", "Add SECURITY.md"),
    ("SUPPORT.md", "Add SUPPORT.md"),
    ("PULL_REQUEST_TEMPLATE.md", "Add PULL_REQUEST_TEMPLATE.md"),
    ("ISSUE_TEMPLATE/bug_report.yml", "Add bug report issue template"),
    ("ISSUE_TEMPLATE/feature_request.yml", "Add feature request issue template"),
]


def get_existing_sha(path):
    """Get SHA of existing file, or None if not found."""
    try:
        req = urllib.request.Request(f"{API}/{path}", headers=headers)
        with urllib.request.urlopen(req) as resp:
            data = json.loads(resp.read())
            return data.get("sha")
    except urllib.error.HTTPError:
        return None


def upload_file(local_path, repo_path, message):
    """Upload a file to GitHub via contents API."""
    with open(os.path.join(STAGING, local_path), "rb") as f:
        content = base64.b64encode(f.read()).decode()

    payload = {"message": message, "content": content}

    sha = get_existing_sha(repo_path)
    if sha:
        payload["sha"] = sha

    data = json.dumps(payload).encode()
    req = urllib.request.Request(f"{API}/{repo_path}", data=data, headers=headers, method="PUT")

    try:
        with urllib.request.urlopen(req) as resp:
            result = json.loads(resp.read())
            print(f"✓ {result['content']['path']} ({result['content']['size']} bytes)")
    except urllib.error.HTTPError as e:
        error_body = e.read().decode()
        print(f"✗ {repo_path}: {e.code} - {error_body}")


print(f"=== Pushing files to {REPO} ===")
for local_path, message in FILES:
    upload_file(local_path, local_path, message)
print("=== Done ===")
