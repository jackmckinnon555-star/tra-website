#!/bin/bash
# Deploy to Netlify using digest API (uploads only changed files)
# Usage: NETLIFY_AUTH_TOKEN=xxx ./scripts/deploy-netlify.sh
set -e

SITE_ID="4059cef5-c464-4486-86b5-9fbfa4a3ee47"
TOKEN="${NETLIFY_AUTH_TOKEN:?Set NETLIFY_AUTH_TOKEN environment variable}"
SITE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
API="https://api.netlify.com/api/v1"

echo "=== Netlify Digest Deploy ==="
echo "Site dir: $SITE_DIR"

# Step 1: Run validation first
echo ""
echo "--- Validating ---"
bash "$SITE_DIR/scripts/validate.sh"
echo ""

# Step 2: Build file digest map
echo "--- Building file digests ---"
DIGEST='{"files":{'
first=true
cd "$SITE_DIR"
for f in $(find . -type f \
  -not -path './.git/*' \
  -not -path './.claude/*' \
  -not -name 'deploy.zip' \
  -not -name 'wrangler.toml' \
  -not -name '.gitignore' \
  -not -name 'DEPLOY.md' \
  -not -name 'README.md' \
  -not -path './scripts/*' \
  -not -path './.github/*' \
  | sort); do
  hash=$(sha1sum "$f" | cut -d' ' -f1)
  path=$(echo "$f" | sed 's|^\./|/|')
  if [ "$first" = true ]; then
    first=false
  else
    DIGEST="$DIGEST,"
  fi
  DIGEST="$DIGEST\"$path\":\"$hash\""
done
DIGEST="$DIGEST}}"

file_count=$(echo "$DIGEST" | grep -o '"/' | wc -l)
echo "  $file_count files hashed"

# Step 3: Create deploy
echo ""
echo "--- Creating deploy ---"
RESULT=$(curl -s -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "$DIGEST" \
  "$API/sites/$SITE_ID/deploys")

DEPLOY_ID=$(echo "$RESULT" | grep -oE '"id":"[^"]*"' | head -1 | sed 's/"id":"//;s/"//')
REQUIRED=$(echo "$RESULT" | grep -o '"required":\[[^]]*\]' | sed 's/"required":\[//;s/\]//' | tr ',' '\n' | sed 's/"//g')
REQ_COUNT=$(echo "$REQUIRED" | grep -c '[a-f0-9]' || true)

echo "  Deploy ID: $DEPLOY_ID"
echo "  Files to upload: $REQ_COUNT"

if [ -z "$DEPLOY_ID" ]; then
  echo "ERROR: Failed to create deploy"
  echo "$RESULT"
  exit 1
fi

# Step 4: Upload required files
if [ "$REQ_COUNT" -gt 0 ]; then
  echo ""
  echo "--- Uploading files ---"
  for hash in $REQUIRED; do
    [ -z "$hash" ] && continue
    # Find the file with this hash
    file=$(find . -type f \
      -not -path './.git/*' \
      -not -path './.claude/*' \
      -not -name 'deploy.zip' \
      -not -path './scripts/*' \
      -not -path './.github/*' \
      -exec sh -c 'h=$(sha1sum "$1" | cut -d" " -f1); [ "$h" = "'"$hash"'" ] && echo "$1"' _ {} \; | head -1)
    if [ -n "$file" ]; then
      path=$(echo "$file" | sed 's|^\./||')
      curl -s -X PUT \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/octet-stream" \
        --data-binary "@$file" \
        "$API/deploys/$DEPLOY_ID/files/$path" > /dev/null
      echo "  uploaded: $path"
    else
      echo "  WARNING: no file found for hash $hash"
    fi
  done
else
  echo "  No new files to upload (all cached)"
fi

# Step 5: Wait for ready
echo ""
echo "--- Waiting for deploy ---"
for i in $(seq 1 30); do
  STATE=$(curl -s -H "Authorization: Bearer $TOKEN" "$API/deploys/$DEPLOY_ID" | grep -oE '"state":"[^"]*"' | sed 's/"state":"//;s/"//')
  if [ "$STATE" = "ready" ]; then
    echo "  Deploy ready!"
    break
  elif [ "$STATE" = "error" ]; then
    echo "  Deploy FAILED"
    exit 1
  fi
  sleep 2
done

# Step 6: Print URL
SSL_URL=$(curl -s -H "Authorization: Bearer $TOKEN" "$API/deploys/$DEPLOY_ID" | grep -oE '"ssl_url":"[^"]*"' | sed 's/"ssl_url":"//;s/"//')
echo ""
echo "=== LIVE: $SSL_URL ==="
