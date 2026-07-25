$content = Get-Content -Path "index.html" -Raw -Encoding UTF8
$pattern = 'https?://[^\s"''><]+'
$matches = [regex]::Matches($content, $pattern)
$urls = $matches | ForEach-Object { $_.Value } | Sort-Object -Unique

$wp_plugins = @()
$wp_core = @()
$elementor_css = @()
$elementor_js = @()
$fonts = @()
$images = @()
$others = @()

foreach ($url in $urls) {
    if ($url -match 'fonts\.googleapis\.com' -or $url -match 'fonts\.gstatic\.com') {
        $fonts += $url
    } elseif ($url -match '\.jpg$' -or $url -match '\.png$' -or $url -match '\.webp$' -or $url -match '\.svg$') {
        $images += $url
    } elseif ($url -match 'elementor' -and $url -match '\.css') {
        $elementor_css += $url
    } elseif ($url -match 'elementor' -and $url -match '\.js') {
        $elementor_js += $url
    } elseif ($url -match 'wp-content/plugins') {
        $wp_plugins += $url
    } elseif ($url -match 'wp-includes') {
        $wp_core += $url
    } else {
        $others += $url
    }
}

Write-Output "=== WP Plugins ==="
$wp_plugins | Out-String | Write-Output
Write-Output "=== WP Core ==="
$wp_core | Out-String | Write-Output
Write-Output "=== Elementor CSS ==="
$elementor_css | Out-String | Write-Output
Write-Output "=== Elementor JS ==="
$elementor_js | Out-String | Write-Output
Write-Output "=== Fonts ==="
$fonts | Out-String | Write-Output
Write-Output "=== Images ==="
$images | Out-String | Write-Output
Write-Output "=== Others ==="
$others | Out-String | Write-Output
