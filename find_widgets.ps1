$content = Get-Content -Path "index.html" -Encoding UTF8
$lineNum = 0
foreach ($line in $content) {
    $lineNum++
    if ($line -match 'swiper|elementor-toggle|elementor-accordion|data-widget_type') {
        Write-Output "$lineNum : $line"
    }
}
