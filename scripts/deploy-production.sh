#!/bin/bash
# Deploy to Cloudflare Pages (production)
# Prerequisites: npm install -g wrangler && wrangler login
# Usage: ./scripts/deploy-production.sh
set -e

DIR="$(cd "$(dirname "$0")/.." && pwd)"
echo "Deploying to Cloudflare Pages..."
cd "$DIR"

wrangler pages deploy . \
  --project-name=tra-website \
  --branch=main \
  --commit-dirty=true

echo ""
echo "Production: https://trackrecordassets.com"
