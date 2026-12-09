#!/bin/bash
# Read-only: list SiteGround Optimizer WP-CLI commands and image tooling available on the server.
export PATH="$HOME/yroc-bin:$PATH"
cd "$HOME/www/yrocconsulting.com/public_html" || exit 1
wp help sg 2>&1 | head -40
echo "== optimize"; wp help sg optimize 2>&1 | head -60
echo "== images"; wp help sg images 2>&1 | head -30
wp eval 'echo "image editors: " . implode(",", array_map(function($e){return $e;}, (array) apply_filters("wp_image_editors", array("WP_Image_Editor_Imagick","WP_Image_Editor_GD")))) . "\n"; echo "webp support (imagick): " . (class_exists("Imagick") && in_array("WEBP", Imagick::queryFormats("WEBP")) ? "yes" : "no") . "\n"; echo "webp support (gd): " . (function_exists("imagewebp") ? "yes" : "no") . "\n";'
