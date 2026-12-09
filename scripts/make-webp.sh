#!/bin/bash
# Create a .webp copy next to every PNG/JPEG upload (and each resized version) that lacks one.
# Additive only: originals are never changed; a copy that would be larger than its original is discarded.
export PATH="$HOME/yroc-bin:$PATH"
cd "$HOME/www/yrocconsulting.com/public_html" || exit 1
mkdir -p "$HOME/yroc-ops"
cat > "$HOME/yroc-ops/make-webp.php" <<'PHP'
<?php
$made = $skip = $fail = 0; $saved = 0;
$ids = get_posts( array( 'post_type' => 'attachment', 'post_mime_type' => array( 'image/png', 'image/jpeg' ), 'post_status' => 'any', 'numberposts' => -1, 'fields' => 'ids' ) );
foreach ( $ids as $id ) {
	$file = get_attached_file( $id );
	if ( ! $file ) { continue; }
	$meta  = wp_get_attachment_metadata( $id );
	$files = array( $file );
	foreach ( (array) ( $meta['sizes'] ?? array() ) as $s ) { $files[] = dirname( $file ) . '/' . $s['file']; }
	if ( ! empty( $meta['original_image'] ) ) { $files[] = dirname( $file ) . '/' . $meta['original_image']; }
	foreach ( array_unique( $files ) as $f ) {
		if ( ! file_exists( $f ) || file_exists( $f . '.webp' ) ) { $skip++; continue; }
		$ed = wp_get_image_editor( $f );
		if ( is_wp_error( $ed ) ) { $fail++; continue; }
		$ed->set_quality( 82 );
		$r = $ed->save( $f . '.webp', 'image/webp' );
		if ( is_wp_error( $r ) || empty( $r['path'] ) ) { $fail++; continue; }
		if ( $r['path'] !== $f . '.webp' ) { rename( $r['path'], $f . '.webp' ); }
		if ( filesize( $f . '.webp' ) >= filesize( $f ) ) { unlink( $f . '.webp' ); $skip++; continue; }
		$saved += filesize( $f ) - filesize( $f . '.webp' );
		$made++;
	}
}
WP_CLI::log( sprintf( 'webp: made %d, skipped %d, failed %d, %.1f MB smaller in total', $made, $skip, $fail, $saved / 1048576 ) );
PHP
wp eval-file "$HOME/yroc-ops/make-webp.php"
echo "webp files: $(find wp-content/uploads -name '*.webp' | wc -l)"
ls -la wp-content/uploads/2025/11/ | grep -i 'ai-terms' | awk '{printf "%9d  %s\n", $5, $9}'
