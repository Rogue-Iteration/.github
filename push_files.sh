#!/bin/bash
set -e

REPO="Rogue-Iteration/.github"
STAGING="/Users/simoneichenauer/Development/rogueiteration/.github-staging"
TOKEN=$(gh auth token)

upload_file() {
  local filepath="$1"
  local repo_path="$2"
  local message="$3"
  
  local content
  content=$(base64 -i "$filepath")
  
  # Check if file exists to get SHA
  local sha
  sha=$(curl -s -H "Authorization: token $TOKEN" \
    "https://api.github.com/repos/$REPO/contents/$repo_path" | \
    python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('sha',''))" 2>/dev/null || echo "")
  
  local payload
  if [ -n "$sha" ] && [ "$sha" != "" ]; then
    payload=$(python3 -c "
import json, sys
print(json.dumps({
    'message': '$message',
    'content': '''$content''',
    'sha': '$sha'
}))
")
  else
    payload=$(python3 -c "
import json
print(json.dumps({
    'message': '$message',
    'content': '''$content'''
}))
")
  fi
  
  local result
  result=$(curl -s -X PUT \
    -H "Authorization: token $TOKEN" \
    -H "Content-Type: application/json" \
    "https://api.github.com/repos/$REPO/contents/$repo_path" \
    -d "$payload")
  
  local created_path
  created_path=$(echo "$result" | python3 -c "import sys,json; print(json.load(sys.stdin).get('content',{}).get('path','ERROR'))" 2>/dev/null || echo "ERROR")
  echo "✓ $created_path"
}

echo "=== Pushing files to $REPO ==="

upload_file "$STAGING/profile/README.md" "profile/README.md" "Add organization profile README"
upload_file "$STAGING/CONTRIBUTING.md" "CONTRIBUTING.md" "Add CONTRIBUTING.md"
upload_file "$STAGING/CODE_OF_CONDUCT.md" "CODE_OF_CONDUCT.md" "Add CODE_OF_CONDUCT.md"
upload_file "$STAGING/SECURITY.md" "SECURITY.md" "Add SECURITY.md"
upload_file "$STAGING/SUPPORT.md" "SUPPORT.md" "Add SUPPORT.md"
upload_file "$STAGING/PULL_REQUEST_TEMPLATE.md" "PULL_REQUEST_TEMPLATE.md" "Add PULL_REQUEST_TEMPLATE.md"
upload_file "$STAGING/ISSUE_TEMPLATE/bug_report.yml" "ISSUE_TEMPLATE/bug_report.yml" "Add bug report issue template"
upload_file "$STAGING/ISSUE_TEMPLATE/feature_request.yml" "ISSUE_TEMPLATE/feature_request.yml" "Add feature request issue template"

echo "=== All files pushed ==="
