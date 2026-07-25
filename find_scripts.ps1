$content = Get-Content -Path "index.html" -Encoding UTF8
$lineNum = 0
foreach ($line in $content) {
    $lineNum++
    if ($line -match '<script[^>]*src') {
        Write-Output "$lineNum : $line"
    }
}
