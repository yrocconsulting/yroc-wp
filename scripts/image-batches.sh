#!/bin/bash
# Run SiteGround Optimizer's image compression and WebP batches until all images are done (max ~45 min).
export PATH="$HOME/yroc-bin:$PATH"
cd "$HOME/www/yrocconsulting.com/public_html" || exit 1
status() {
  printf 'unoptimized=%s  non_webp=%s  webp_files=%s  uploads=%s\n' \
    "$(wp option get siteground_optimizer_total_unoptimized_images 2>/dev/null)" \
    "$(wp option get siteground_optimizer_total_non_converted_images 2>/dev/null)" \
    "$(find wp-content/uploads -name '*.webp' | wc -l)" "$(du -sh wp-content/uploads | cut -f1)"
}
status
same=0; last=""
for i in $(seq 1 90); do
  wp eval 'do_action("siteground_optimizer_start_image_optimization_cron"); do_action("siteground_optimizer_start_webp_conversion_cron");' >/dev/null 2>&1
  now=$(status); echo "[$i] $now"
  [ "$now" = "$last" ] && same=$((same+1)) || same=0
  last=$now
  case "$now" in unoptimized=0\ \ non_webp=0*) echo "All images done."; break;; esac
  [ $same -ge 4 ] && { echo "No progress in 4 rounds; stopping."; break; }
  sleep 20
done
wp sg purge >/dev/null 2>&1 || true
