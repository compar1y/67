$html = Get-Content -Path "index.html" -Raw -Encoding UTF8
$old = '<script id="swiper-js" src="assets/js/swiper.min.js"></script>'
$new = '<script src="assets/js/swiper.min.js" defer></script><script src="assets/js/main.js" defer></script>'
$html = $html.Replace($old, $new)
$html | Set-Content -Path "index.html" -Encoding UTF8
Write-Host "Swiper + main.js injected."
