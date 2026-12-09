#!/bin/bash
# Read-only: find the SiteGround Optimizer hooks/methods for bulk WebP and image optimization.
P="$HOME/www/yrocconsulting.com/public_html/wp-content/plugins/sg-cachepress"
grep -rnoE "(add_action|wp_schedule_single_event|wp_schedule_event)\([^;]{0,140}(webp|optimiz)[^;]{0,80}" "$P/core" 2>/dev/null | grep -iv test | head -30
echo "== classes"; grep -rlE "class Images_Optimizer_Webp|class Images_Optimizer\b" "$P/core" | head
grep -nE "public function (initialize_optimization|start_optimization|process_batch|initialize|optimize_images|start_conversion)" $(grep -rlE "class Images_Optimizer" "$P/core") | head -20
