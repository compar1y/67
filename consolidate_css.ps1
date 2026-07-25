$html = Get-Content -Path "index.html" -Raw -Encoding UTF8

# Extract all inline <style> blocks (NOT those with id= which are important system styles)
# and consolidate into page.css
$stylePattern = '(?s)<style>(\s*)(.*?)</style>'
$allStyles = [regex]::Matches($html, $stylePattern)

$consolidatedCSS = @()
foreach ($match in $allStyles) {
    $css = $match.Groups[2].Value.Trim()
    if ($css.Length -gt 0) {
        $consolidatedCSS += $css
    }
}

# Write to page.css
$consolidatedCSS -join "`n`n" | Set-Content -Path "assets/css/page.css" -Encoding UTF8
Write-Host "Extracted $($allStyles.Count) style blocks into assets/css/page.css"

# Remove all anonymous <style> blocks from HTML
$html = [regex]::Replace($html, '(?s)<style>\s*.*?</style>', '')

# Add the consolidated page.css link in head, just before </head>
$html = $html.Replace('</head>', '<link rel="stylesheet" href="assets/css/page.css">' + "`n" + '</head>')

$html | Set-Content -Path "index.html" -Encoding UTF8
Write-Host "HTML updated."
