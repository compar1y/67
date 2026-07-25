$content = Get-Content -Path "index.html" -Encoding UTF8
$lineNum = 0
$found = 0
foreach ($line in $content) {
    $lineNum++
    if ($line -match 'materialesdigitalespro\.shop|wp-includes|wp-content/plugins|wp-content/themes|wp-json|api\.w\.org|s\.w\.org') {
        Write-Output "FOUND (line $lineNum): $line"
        $found++
    }
}
if ($found -eq 0) {
    Write-Output "CLEAN: No external WP/Hostinger URLs found!"
} else {
    Write-Output "TOTAL REMAINING: $found lines"
}
