$html = Get-Content -Path "index.html" -Raw -Encoding UTF8

# 1. Remove jQuery (head) - lines 61-62
$html = $html -replace '<script id="jquery-core-js"[^>]+></script>', ''
$html = $html -replace '<script id="jquery-migrate-js"[^>]+></script>', ''

# 2. Remove Elementor meta generator tag
$html = $html -replace '<meta name="generator" content="Elementor[^>]+>', ''

# 3. Remove WP block inline styles (wp-img-auto-sizes, wp-block-library, wp-block-template-skip-link - these are WP-only)
$html = [regex]::Replace($html, '(?s)<style id="wp-img-auto-sizes-contain-inline-css">.*?</style>', '')
$html = [regex]::Replace($html, '(?s)<style id="wp-block-library-inline-css">.*?</style>', '')
$html = [regex]::Replace($html, '(?s)<style id="wp-block-template-skip-link-inline-css">.*?</style>', '')

# 4. Remove Google Fonts external CSS (will serve locally or remove if not used)
$html = $html -replace '<link[^>]+elementor-gf-roboto-css[^>]+>', ''
$html = $html -replace '<link[^>]+elementor-gf-robotoslab-css[^>]+>', ''
$html = $html -replace '<link[^>]+elementor-gf-sairaextracondensed-css[^>]+>', ''
$html = $html -replace '<link[^>]+elementor-gf-inter-css[^>]+>', ''
$html = $html -replace '<link[^>]+elementor-gf-poppins-css[^>]+>', ''

# 5. Remove hostinger reach subscription CSS/JS (not used in page)
$html = $html -replace "<link[^>]+hostinger-reach-subscription-block-css[^>]+>", ''

# 6. Remove all heavy WP/Elementor/Hostinger scripts from footer (but keep swiper)
$html = $html -replace '<script id="hostinger-reach-subscription-block-view-js"[^>]+></script>', ''
$html = $html -replace '<script id="wp-hooks-js"[^>]+></script>', ''
$html = $html -replace '<script id="wp-i18n-js"[^>]+></script>', ''
$html = [regex]::Replace($html, '(?s)<script id="wp-i18n-js-after">.*?</script>', '')
$html = $html -replace '<script id="hostinger-ai-scripts-js"[^>]+></script>', ''
$html = $html -replace '<script id="elementor-webpack-runtime-js"[^>]+></script>', ''
$html = $html -replace '<script id="elementor-frontend-modules-js"[^>]+></script>', ''
$html = $html -replace '<script id="jquery-ui-core-js"[^>]+></script>', ''
$html = [regex]::Replace($html, '(?s)<script id="elementor-frontend-js-before">.*?</script>', '')
$html = $html -replace '<script id="elementor-frontend-js"[^>]+></script>', ''
# Remove hostinger subscription inline data
$html = [regex]::Replace($html, '(?s)<script[^>]*>\s*var hostinger_reach_subscription_block_data.*?</script>', '')

# 7. Remove emoji inline script block
$html = [regex]::Replace($html, '(?s)<script id="wp-emoji-settings"[^>]+>.*?</script>', '')
$html = [regex]::Replace($html, '(?s)<script type="module">\s*/\*! This file is auto-generated \*/.*?</script>', '')

# 8. Replace swiper-js with swiper + our main.js (after swiper)
$html = $html -replace '<script id="swiper-js" src="assets/js/swiper\.min\.js"></script>', '<script src="assets/js/swiper.min.js" defer></script>' + "`n" + '<script src="assets/js/main.js" defer></script>'

$html | Set-Content -Path "index.html" -Encoding UTF8
Write-Host "Script cleanup done."
