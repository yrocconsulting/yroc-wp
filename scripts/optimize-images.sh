#!/bin/bash
# Turn on SiteGround Optimizer image optimization for the live site:
# keep originals (backup-media), lossy compression, WebP copies. Safe to re-run.
export PATH="$HOME/yroc-bin:$PATH"
cd "$HOME/www/yrocconsulting.com/public_html" || exit 1
wp sg optimize backup-media enable
wp sg images --compression-level=2
wp sg optimize webp enable
echo "== status"
for o in backup-media webp; do printf '%s: ' "$o"; wp sg status "$o" 2>&1 | tail -n1; done
wp option list --search='siteground_optimizer_*' --fields=option_name,option_value 2>/dev/null | grep -E 'image|webp|compression|backup|quality'
wp cron event list --fields=hook,next_run_relative 2>/dev/null | grep -i siteground
echo "webp copies now: $(find wp-content/uploads -name '*.webp' | wc -l)"
echo "== .htaccess webp rules"; grep -n -i -A8 'webp' .htaccess | head -30
