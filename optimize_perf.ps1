$html = Get-Content -Path "index.html" -Raw -Encoding UTF8

# ===================================================================
# 1. LAZY LOADING: Add loading="lazy" to all images EXCEPT the first 3
#    (which are likely above the fold)
# ===================================================================
$imgCount = 0
$html = [regex]::Replace($html, '(<img\b[^>]*?)(/?>)', {
    param($m)
    $tag = $m.Groups[1].Value
    $close = $m.Groups[2].Value
    
    # Skip if already has loading attribute
    if ($tag -match 'loading=') {
        return $m.Value
    }
    
    $script:imgCount++
    
    # First 3 images: eager (above the fold), rest: lazy
    if ($script:imgCount -le 3) {
        return $tag + ' loading="eager"' + $close
    } else {
        return $tag + ' loading="lazy"' + $close
    }
})

Write-Host "Processed $imgCount images for lazy loading."

# ===================================================================
# 2. DEFER non-critical CSS: Convert blocking <link rel=stylesheet>
#    for non-critical CSS to use media="print" + onload trick
#    (Keep critical: frontend.min.css, post-308.css, global.css, base-desktop.css, page.css)
#    Defer: widget-*.css, swiper.css, subscription.css, e-animation*.css, e-swiper.css
# ===================================================================
$deferPatterns = @(
    'widget-heading.min.css',
    'widget-image.min.css',
    'widget-icon-list.min.css',
    'e-animation-pulse.min.css',
    'swiper.min.css',
    'e-swiper.min.css',
    'widget-image-carousel.min.css',
    'widget-image-box.min.css',
    'widget-divider.min.css',
    'widget-toggle.min.css',
    'subscription.css',
    'post-5.css',
    'style.min.css'
)

foreach ($pattern in $deferPatterns) {
    # Convert: <link rel='stylesheet' href='...' media='all' />
    # To: <link rel='stylesheet' href='...' media='print' onload="this.media='all'" />
    $escapedPattern = [regex]::Escape($pattern)
    $html = [regex]::Replace($html, 
        "(<link[^>]+$escapedPattern[^>]+)media='all'([^>]*/?>)",
        '$1media="print" onload="this.media=''all''"$2')
    $html = [regex]::Replace($html, 
        "(<link[^>]+$escapedPattern[^>]+)media=""all""([^>]*/?>)",
        '$1media="print" onload="this.media=''all''"$2')
}

Write-Host "Deferred non-critical CSS."

# ===================================================================
# 3. Add preconnect hints for wiapy.com (checkout links) and remove  
#    any lingering Google Fonts external calls
# ===================================================================
$preconnects = @"
<link rel="preconnect" href="https://pay.wiapy.com">
<link rel="dns-prefetch" href="https://pay.wiapy.com">
"@

$html = $html.Replace('<meta charset="UTF-8">', '<meta charset="UTF-8">' + "`n" + $preconnects)

Write-Host "Added preconnect hints."

# ===================================================================
# 4. Set fetchpriority="high" on the LCP image (hero/main product image)
#    Find the first image that has fetchpriority already set and ensure it's high
# ===================================================================
# The hero image should already have fetchpriority="high" from WP, but let's ensure
$html = $html -replace '(<img[^>]+fetchpriority=")[^"]*("[^>]+ChatGPT-Image-23-de-jul[^>]+>)', '$1high$2'

Write-Host "Set fetchpriority=high on LCP candidate."

$html | Set-Content -Path "index.html" -Encoding UTF8
Write-Host "Phase 2 image & CSS optimizations applied."
