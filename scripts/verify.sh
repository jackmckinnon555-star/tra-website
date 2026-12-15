#!/bin/bash
# Verify all pages return 200
# Usage: ./scripts/verify.sh [base_url]
set -e

BASE="${1:-https://tra-design-gallery.netlify.app}"

echo "Verifying: $BASE"
echo ""

PAGES="/ strategy.html track-record.html about.html videos.html blog.html resources.html contact.html faq.html learnmore.html privacy.html terms.html disclaimers.html 404.html robots.txt sitemap.xml images/favicon.svg images/og-default.jpg"

FAIL=0
for p in $PAGES; do
  CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE/$p")
  if [ "$CODE" = "200" ]; then
    printf "  %-30s %s\n" "$p" "OK"
  else
    printf "  %-30s %s FAIL\n" "$p" "$CODE"
    FAIL=$((FAIL + 1))
  fi
done

echo ""
[ "$FAIL" -eq 0 ] && echo "All pages OK" || echo "$FAIL pages FAILED"

echo ""
echo "Redirects:"
for old in /team /videos-1 /join-the-deal-flow-list /terms-and-conditions /privacy-policy; do
  CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE$old")
  DEST=$(curl -s -o /dev/null -w "%{redirect_url}" "$BASE$old")
  printf "  %-30s %s → %s\n" "$old" "$CODE" "$DEST"
done
