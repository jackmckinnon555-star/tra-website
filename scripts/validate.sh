#!/bin/bash
# Pre-deploy validation for Track Record Assets site
# Usage: ./scripts/validate.sh
set -e

SITE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$SITE_DIR"
FAIL=0

echo "=== TRA Site Validation ==="
echo ""

# 1. Check all 14 HTML files exist
echo "--- Required files ---"
REQUIRED_FILES="index.html strategy.html track-record.html about.html videos.html blog.html resources.html contact.html faq.html learnmore.html privacy.html terms.html disclaimers.html 404.html"
for f in $REQUIRED_FILES; do
  if [ -f "$f" ]; then
    printf "  %-25s OK\n" "$f"
  else
    printf "  %-25s MISSING\n" "$f"
    FAIL=$((FAIL + 1))
  fi
done

# Check infrastructure files
for f in _headers _redirects robots.txt sitemap.xml images/favicon.svg images/favicon.ico images/og-default.jpg; do
  if [ -f "$f" ]; then
    printf "  %-25s OK\n" "$f"
  else
    printf "  %-25s MISSING\n" "$f"
    FAIL=$((FAIL + 1))
  fi
done

# 2. No TODO/FIXME/PLACEHOLDER
echo ""
echo "--- Placeholder text ---"
TODOS=$(grep -rn 'TODO\|FIXME' *.html 2>/dev/null | grep -v '::placeholder' | wc -l)
if [ "$TODOS" -eq 0 ]; then
  echo "  No TODO/FIXME found: OK"
else
  echo "  FOUND $TODOS occurrences: FAIL"
  grep -rn 'TODO\|FIXME' *.html 2>/dev/null | grep -v '::placeholder' | head -10 | sed 's/^/    /'
  FAIL=$((FAIL + 1))
fi

# 3. HubSpot tracking on every page
echo ""
echo "--- HubSpot tracking ---"
for f in $REQUIRED_FILES; do
  if grep -q 'hs-script-loader' "$f"; then
    printf "  %-25s OK\n" "$f"
  else
    printf "  %-25s MISSING\n" "$f"
    FAIL=$((FAIL + 1))
  fi
done

# 4. No broken href="#" (excluding FAQ toggles)
echo ""
echo "--- Broken links ---"
BROKEN=$(grep -n 'href="#"' *.html | grep -v 'accordion\|toggle\|faq\|FAQ\|aria-controls' | wc -l)
if [ "$BROKEN" -eq 0 ]; then
  echo "  No broken href=\"#\" links: OK"
else
  echo "  Found $BROKEN broken links: FAIL"
  grep -n 'href="#"' *.html | grep -v 'accordion\|toggle\|faq\|FAQ\|aria-controls' | head -5 | sed 's/^/    /'
  FAIL=$((FAIL + 1))
fi

# 5. No Squarespace CDN references
echo ""
echo "--- External dependencies ---"
SQ=$(grep -ril 'squarespace-cdn\|sqsp.com' *.html 2>/dev/null | wc -l)
if [ "$SQ" -eq 0 ]; then
  echo "  No Squarespace CDN refs: OK"
else
  echo "  Squarespace refs in $SQ files: FAIL"
  FAIL=$((FAIL + 1))
fi

# 6. Check referenced images exist
echo ""
echo "--- Image references ---"
IMG_MISSING=0
for f in $REQUIRED_FILES; do
  for img in $(grep -oE 'src="images/[^"]*"' "$f" | sed 's/src="//;s/"//'); do
    if [ ! -f "$img" ]; then
      echo "  MISSING: $img (referenced in $f)"
      IMG_MISSING=$((IMG_MISSING + 1))
    fi
  done
done
if [ "$IMG_MISSING" -eq 0 ]; then
  echo "  All referenced images exist: OK"
else
  echo "  $IMG_MISSING images missing: FAIL"
  FAIL=$((FAIL + 1))
fi

# 7. Title tags under 60 chars
echo ""
echo "--- Title tags ---"
LONG_TITLES=0
for f in $REQUIRED_FILES; do
  title=$(grep -o '<title>[^<]*</title>' "$f" | sed 's/<[^>]*>//g')
  len=${#title}
  if [ "$len" -gt 60 ]; then
    echo "  $f: $len chars (too long): \"$title\""
    LONG_TITLES=$((LONG_TITLES + 1))
  fi
done
if [ "$LONG_TITLES" -eq 0 ]; then
  echo "  All titles under 60 chars: OK"
else
  FAIL=$((FAIL + 1))
fi

# 8. Meta descriptions under 160 chars
echo ""
echo "--- Meta descriptions ---"
LONG_DESC=0
for f in $REQUIRED_FILES; do
  desc=$(grep -o 'name="description" content="[^"]*"' "$f" | sed 's/name="description" content="//;s/"$//')
  len=${#desc}
  if [ "$len" -gt 160 ]; then
    echo "  $f: $len chars (too long)"
    LONG_DESC=$((LONG_DESC + 1))
  fi
done
if [ "$LONG_DESC" -eq 0 ]; then
  echo "  All descriptions under 160 chars: OK"
else
  FAIL=$((FAIL + 1))
fi

# Summary
echo ""
echo "=============================="
if [ "$FAIL" -eq 0 ]; then
  echo "ALL CHECKS PASSED"
else
  echo "$FAIL CHECK(S) FAILED"
  exit 1
fi
