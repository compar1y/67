$htmlFile = "index.html"
$content = Get-Content -Path $htmlFile -Raw -Encoding UTF8

# Remove feed links
$content = $content -replace '<link rel="alternate" type="application/rss\+xml"[^>]+>', ''
# Remove oEmbed links
$content = $content -replace '<link rel="alternate" title="oEmbed[^>]+>', ''
# Remove wp-json links
$content = $content -replace '<link rel="https://api.w.org/"[^>]+>', ''
$content = $content -replace '<link rel="alternate" title="JSON"[^>]+>', ''
# Remove EditURI
$content = $content -replace '<link rel="EditURI"[^>]+>', ''
# Remove WP Generator
$content = $content -replace '<meta name="generator" content="WordPress[^>]+>', ''
# Remove Canonical and shortlink to old domain
$content = $content -replace '<link rel="canonical" href="https://materialesdigitalespro\.shop/" />', ''
$content = $content -replace "<link rel='shortlink' href='https://materialesdigitalespro\.shop/' />", ''

# Remove emoji styles
$emojiStylePattern = '(?s)<style id="wp-emoji-styles-inline-css">.*?</style>'
$content = $content -replace $emojiStylePattern, ''

# Remove emoji scripts (even if local path now)
$emojiScriptPattern1 = '<script[^>]+src="[^"]*wp-emoji-loader\.min\.js"[^>]*></script>'
$emojiScriptPattern2 = '<script[^>]+src="[^"]*wp-emoji-release\.min\.js"[^>]*></script>'
$content = $content -replace $emojiScriptPattern1, ''
$content = $content -replace $emojiScriptPattern2, ''

# Remove elementor frontend script (we will handle it differently, or just let it load locally for now)
# Wait, Phase 1 says "Limpeza do head: tags inúteis". I will not remove Elementor JS yet.

# Clean up empty lines left behind
$content = $content -replace '(?m)^\s*\r?\n', ''

$content | Set-Content -Path $htmlFile -Encoding UTF8
Write-Host "Cleaned head."
