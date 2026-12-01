$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'KFGYR\PowerMeter'
$version = 'power-meter-v0.1.0'
$target = Join-Path $root $version
$assetName = 'power-meter-adapter-win-x64.zip'
$agentUrl = 'https://github.com/mtconnect/cppagent/releases/download/v2.8.0.4/agent-2.8.0.4-win64.zip'
$agentHash = '5a48699d1a37bc3248c14a74d9aa0aaa7c28a22bba955015ebdf5125aceb55b5'
$required = @('PowerMeterAdapter.exe', '_internal\python312.dll', 'agent\bin\agent.exe', 'agent.cfg', 'Devices.xml', 'Start-PowerMonitor.ps1')
$missing = @($required | Where-Object { -not (Test-Path -LiteralPath (Join-Path $target $_) -PathType Leaf) })
if ($missing.Count -eq 0) {
    Write-Output "Installation verified at $target"
    exit 0
}

function Get-VerifiedZip($url, $path, $sha256) {
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $path
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $sha256) {
        throw "SHA-256 mismatch for $url"
    }
}

New-Item -ItemType Directory -Force $root | Out-Null
$stage = Join-Path $root ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $stage | Out-Null
try {
    $release = Invoke-RestMethod -Uri "https://api.github.com/repos/kolosmile/kfgyr-monitoring/releases/tags/$version"
    $asset = $release.assets | Where-Object name -eq $assetName
    if ($asset.digest -notmatch '^sha256:([a-f0-9]{64})$') { throw 'Missing adapter SHA-256 digest' }
    $zip = Join-Path $stage 'adapter.zip'
    Get-VerifiedZip "https://github.com/kolosmile/kfgyr-monitoring/releases/download/$version/$assetName" $zip $Matches[1]
    $bundle = Join-Path $stage 'bundle'
    Expand-Archive -LiteralPath $zip -DestinationPath $bundle
    $zip = Join-Path $stage 'agent.zip'
    Get-VerifiedZip $agentUrl $zip $agentHash
    Expand-Archive -LiteralPath $zip -DestinationPath $stage
    Move-Item -LiteralPath (Join-Path $stage 'agent-2.8.0.4-win64') -Destination (Join-Path $bundle 'agent')
    foreach ($file in $required) {
        if (-not (Test-Path -LiteralPath (Join-Path $bundle $file) -PathType Leaf)) { throw "Missing $file" }
    }
    if (Test-Path -LiteralPath $target) {
        Move-Item -LiteralPath $target -Destination "$target.incomplete-$([guid]::NewGuid())"
    }
    Move-Item -LiteralPath $bundle -Destination $target
    Write-Output "Installed at $target"
} finally {
    $resolved = (Resolve-Path -LiteralPath $stage).Path
    if ([IO.Path]::GetDirectoryName($resolved) -eq (Resolve-Path -LiteralPath $root).Path) {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
