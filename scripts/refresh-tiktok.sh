#!/bin/bash
# Refresh TikTok video previews on videos.html with the 3 most recent videos
# Usage: ./scripts/refresh-tiktok.sh
set -e

SITE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
THUMB_DIR="$SITE_DIR/images/video-thumbs"
VIDEOS_HTML="$SITE_DIR/videos.html"
ACCOUNT="trackrecordassets"
OEMBED_API="https://www.tiktok.com/oembed"

echo "=== TikTok Video Refresh ==="
echo ""

# Step 1: Get the 3 most recent video IDs from the TikTok page
# We use the oEmbed API to validate video IDs
# The caller should provide video IDs, or we use the existing ones from videos.html

# Extract current video IDs from videos.html
CURRENT_IDS=$(grep -oE "tiktok.com/@$ACCOUNT/video/[0-9]+" "$VIDEOS_HTML" | grep -oE '[0-9]+$' | sort -u)
echo "Current video IDs:"
for id in $CURRENT_IDS; do
  echo "  $id"
done

echo ""
echo "Fetching video info from TikTok oEmbed API..."
echo ""

# Step 2: For each video, get title and thumbnail
i=0
for id in $CURRENT_IDS; do
  i=$((i + 1))
  RESULT=$(curl -s "$OEMBED_API?url=https://www.tiktok.com/@$ACCOUNT/video/$id")

  TITLE=$(echo "$RESULT" | grep -o '"title":"[^"]*"' | sed 's/"title":"//;s/"$//' | head -c 60)
  THUMB_URL=$(echo "$RESULT" | grep -o '"thumbnail_url":"[^"]*"' | sed 's/"thumbnail_url":"//;s/"$//')

  if [ -z "$THUMB_URL" ]; then
    echo "  Video $id: FAILED to fetch (may be deleted or private)"
    continue
  fi

  echo "  Video $id:"
  echo "    Title: $TITLE"

  # Download thumbnail
  THUMB_FILE="$THUMB_DIR/tiktok-$i.jpg"
  curl -s -L -o "$THUMB_FILE" "$THUMB_URL"
  SIZE=$(wc -c < "$THUMB_FILE")
  echo "    Thumbnail: tiktok-$i.jpg ($SIZE bytes)"
done

echo ""
echo "=== Thumbnails updated in $THUMB_DIR ==="
echo ""
echo "To update video IDs, edit videos.html and change the tiktok.com/@$ACCOUNT/video/ URLs."
echo "Then run: ./scripts/deploy-netlify.sh"
