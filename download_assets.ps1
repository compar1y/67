$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$htmlFile = "index.html"
$content = Get-Content -Path $htmlFile -Raw -Encoding UTF8

$dirs = @("assets/images", "assets/css", "assets/js", "assets/fonts")
foreach ($dir in $dirs) {
    if (-not (Test-Path -Path $dir)) {
        New-Item -ItemType Directory -Path $dir | Out-Null
    }
}

$pattern = 'https://materialesdigitalespro\.shop/[^\s"''><]+'
$matches = [regex]::Matches($content, $pattern)
$urls = $matches | ForEach-Object { $_.Value } | Sort-Object -Unique

foreach ($url in $urls) {
    if ($url -match "wp-json" -or $url -match "xmlrpc" -or $url -match "comments/feed" -or $url.EndsWith("/feed/") -or $url.EndsWith("/")) {
        continue
    }

    $folder = "assets/images"
    if ($url -match "\.css") { $folder = "assets/css" }
    elseif ($url -match "\.js") { $folder = "assets/js" }
    elseif ($url -match "\.ttf" -or $url -match "\.woff") { $folder = "assets/fonts" }

    $uri = [System.Uri]::new($url)
    $filename = [System.IO.Path]::GetFileName($uri.AbsolutePath)
    if ([string]::IsNullOrEmpty($filename)) { continue }

    $localPath = Join-Path -Path $folder -ChildPath $filename

    if (-not (Test-Path -Path $localPath)) {
        try {
            Invoke-WebRequest -Uri $url -OutFile $localPath -UseBasicParsing -Headers @{"User-Agent"="Mozilla/5.0"}
            Write-Host "Downloaded: $url -> $localPath"
        } catch {
            Write-Host "Failed to download $url : $_"
        }
    }

    $localHtmlPath = "$folder/$filename"
    $content = $content.Replace($url, $localHtmlPath)
}

# Fix paths for images that might have query params stripped
$content | Set-Content -Path $htmlFile -Encoding UTF8
Write-Host "Done downloading assets and updating HTML."
