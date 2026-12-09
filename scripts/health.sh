#!/bin/bash
# Read-only health report for the live site.
export PATH="$HOME/yroc-bin:$PATH"
cd "$HOME/www/yrocconsulting.com/public_html" || exit 1
echo "== WordPress"; wp core version; wp eval 'echo "PHP " . PHP_VERSION . "\n";'
echo "== Plugins"; wp plugin list --fields=name,status,version,update
echo "== SiteGround Optimizer options"
wp option list --search='siteground_optimizer_*' --fields=option_name,option_value 2>/dev/null | grep -vE 'siteground_optimizer_(.*_(log|stats|data|notice|version|whitelisted|excluded).*)' | head -80
echo "== Media"; echo "attachments: $(wp post list --post_type=attachment --format=count)"
du -sh wp-content/uploads 2>/dev/null
echo "largest uploads:"; find wp-content/uploads -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \) -size +300k -printf '%s %p\n' 2>/dev/null | sort -rn | head -10 | awk '{printf "  %6d KB  %s\n", $1/1024, $2}'
echo "webp copies: $(find wp-content/uploads -name '*.webp' | wc -l)"
echo "== Cron"; wp cron event list --fields=hook,next_run_relative --format=table 2>/dev/null | head -25
echo "DISABLE_WP_CRON: $(wp config get DISABLE_WP_CRON 2>/dev/null || echo not set)"
echo "== PHP error log (last 15)"; for f in php_errorlog wp-content/debug.log; do [ -f "$f" ] && { ls -la "$f"; tail -n 15 "$f"; }; done
echo "== Autoloaded options size"; wp db query "SELECT ROUND(SUM(LENGTH(option_value))/1024) AS autoload_kb FROM $(wp db prefix)options WHERE autoload IN ('yes','on','auto-on','auto')" --skip-column-names
echo "== Object cache"; wp cache type
