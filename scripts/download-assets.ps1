$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$workspace = Split-Path -Parent $PSScriptRoot
$archiveDirectory = Join-Path $workspace 'tools/asset-downloads'
$assetDirectory = Join-Path $workspace 'rooftop-pursuit/global/assets/vendor'
New-Item -ItemType Directory -Path $archiveDirectory -Force | Out-Null
New-Item -ItemType Directory -Path $assetDirectory -Force | Out-Null
$packs = @(
    'platformer-pack-industrial',
    'platformer-art-buildings',
    'platformer-characters',
    'background-elements',
    'impact-sounds',
    'ui-audio',
    'music-jingles'
)
$manifest = @()
foreach ($pack in $packs) {
    $source = 'https://kenney.nl/assets/' + $pack
    $session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
    $page = Invoke-WebRequest -UseBasicParsing -Uri $source -WebSession $session
    $downloadId = [regex]::Match($page.Content, "data-download-id='([^']+)'").Groups[1].Value
    if (-not $downloadId) { throw "Missing download button for $pack" }
    $headers = @{ Referer = $source; 'Sec-Fetch-Site' = 'same-origin'; 'Sec-Fetch-Mode' = 'cors'; Accept = 'application/json' }
    $link = Invoke-RestMethod -Uri ('https://kenney.nl/download-link/' + $downloadId) -WebSession $session -Headers $headers
    if (-not $link.url) { throw "No download link returned for $pack" }
    $downloadUri = [Uri]$link.url
    if ($downloadUri.Host -ne 'kenney.nl' -or $downloadUri.Scheme -ne 'https') {
        throw "Unexpected download origin: $downloadUri"
    }
    $archive = Join-Path $archiveDirectory ($pack + '.zip')
    Invoke-WebRequest -UseBasicParsing -Uri $downloadUri.AbsoluteUri -WebSession $session -Headers @{ Referer = $source } -OutFile $archive
    $destination = Join-Path $assetDirectory $pack
    Expand-Archive -LiteralPath $archive -DestinationPath $destination -Force
    $licenses = @(Get-ChildItem -LiteralPath $destination -Recurse -File | Where-Object { $_.Name -match 'license|licence' })
    if ($licenses.Count -eq 0) { throw "Missing included license for $pack" }
    $files = @(Get-ChildItem -LiteralPath $destination -Recurse -File)
    $manifest += [ordered]@{
        pack = $pack
        author = 'Kenney'
        source = $source
        license = 'CC0-1.0'
        archive_sha256 = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
        files = $files.Count
        bytes = ($files | Measure-Object -Property Length -Sum).Sum
    }
    Write-Output ("Downloaded {0}: {1} files, license included" -f $pack, $files.Count)
}
$manifest | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $assetDirectory 'manifest.json') -Encoding UTF8
Write-Output 'All asset packs downloaded and extracted.'
