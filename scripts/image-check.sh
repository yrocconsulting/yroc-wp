#!/bin/bash
# Read-only: show file sizes, WebP copies and backups for one image, and what the origin serves.
export PATH="$HOME/yroc-bin:$PATH"
cd "$HOME/www/yrocconsulting.com/public_html" || exit 1
ls -la wp-content/uploads/2025/11/ | grep -i 'ai-terms' | awk '{printf "%9d  %s\n", $5, $9}'
echo "== backups"; find wp-content/uploads -path '*bak*' -o -name '*.bak' 2>/dev/null | head -5; find wp-content -maxdepth 3 -iname '*backup*' -type d 2>/dev/null | head
echo "== sample of webp names"; find wp-content/uploads -name '*.webp' | head -5
echo "== attachment meta for ai-terms"
ID=$(wp post list --post_type=attachment --name=ai-terms --field=ID 2>/dev/null | head -1); echo "id=$ID"
[ -n "$ID" ] && wp post meta list "$ID" --fields=meta_key,meta_value 2>/dev/null | grep -iE 'siteground|optimiz|webp|compress' | cut -c1-160
echo "== origin response (bypassing Sucuri)"
IP=$(hostname -I 2>/dev/null | awk '{print $1}'); echo "ip=$IP"
for a in 'image/webp,*/*' 'image/png'; do curl -sk -o /dev/null -w "Accept $a -> %{http_code} %{content_type} %{size_download}\n" --resolve yrocconsulting.com:443:$IP -H "Accept: $a" https://yrocconsulting.com/wp-content/uploads/2025/11/ai-terms-768x512.png; done
echo "== htaccess / nginx webp hints"; grep -rniE 'webp' .htaccess wp-content/uploads/.htaccess 2>/dev/null | head
