#!/bin/sh
# Usage: ./set-domain.sh https://your-domain.com
# Makes the share image absolute and adds canonical / og:url tags. Safe to run again with a new domain.
set -e
D="${1%/}"
[ -z "$D" ] && { echo "usage: ./set-domain.sh https://your-domain.com"; exit 1; }
cd "$(dirname "$0")"
for f in index.html privacy.html; do
  page=""; [ "$f" = "privacy.html" ] && page="privacy.html"
  perl -0pi -e 's#\n<link rel="canonical"[^\n]*##; s#\n<meta property="og:url"[^\n]*##' "$f"
  perl -0pi -e "s#<meta property=\"og:image\" content=\"[^\"]*\">#<meta property=\"og:image\" content=\"$D/og.png?v=2\">#" "$f"
  perl -0pi -e "s#(<meta name=\"theme-color\"[^\n]*)#\$1\n<link rel=\"canonical\" href=\"$D/$page\">\n<meta property=\"og:url\" content=\"$D/$page\">#" "$f"
done
printf 'User-agent: *\nAllow: /\n\nSitemap: %s/sitemap.xml\n' "$D" > robots.txt
printf '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n  <url><loc>%s/</loc></url>\n  <url><loc>%s/privacy.html</loc></url>\n</urlset>\n' "$D" "$D" > sitemap.xml
echo "done: $D"
