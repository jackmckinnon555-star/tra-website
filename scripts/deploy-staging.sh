#!/bin/bash
# Deploy to Netlify (staging)
# Usage: NETLIFY_AUTH_TOKEN=xxx ./scripts/deploy-staging.sh
set -e

SITE_ID="4059cef5-c464-4486-86b5-9fbfa4a3ee47"
DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "Deploying to Netlify staging..."

cd "$DIR"
rm -f deploy.zip
powershell -ExecutionPolicy Bypass -File "$(dirname "$DIR")/make-zip.ps1" 2>/dev/null || {
  # Fallback if make-zip.ps1 not available
  zip -r deploy.zip . -x ".git/*" "scripts/*" ".github/*" "*.zip" ".gitignore" "README.md" "DEPLOY.md" "wrangler.toml"
}

curl -s -X POST "https://api.netlify.com/api/v1/sites/$SITE_ID/deploys" \
  -H "Authorization: Bearer $NETLIFY_AUTH_TOKEN" \
  -H "Content-Type: application/zip" \
  --data-binary "@deploy.zip" | grep -o '"state":"[^"]*"\|"url":"[^"]*"'

rm -f deploy.zip
echo ""
echo "Staging: https://tra-design-gallery.netlify.app"
