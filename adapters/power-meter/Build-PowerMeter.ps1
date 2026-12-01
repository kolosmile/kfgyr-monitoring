param([Parameter(Mandatory=$true)][string]$OutputDirectory)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $OutputDirectory | Out-Null
$destination = (Resolve-Path -LiteralPath $OutputDirectory).Path
$work = Join-Path $destination 'build'
$bundle = Join-Path $work 'bundle'
Push-Location $PSScriptRoot
try {
    python -m PyInstaller --clean --noconfirm --onedir --name PowerMeterAdapter --distpath $bundle --workpath $work --specpath $work adapter.py
    if ($LASTEXITCODE -ne 0) { throw 'Adapter build failed' }
    Copy-Item agent.cfg,Devices.xml,Start-PowerMonitor.ps1 -Destination (Join-Path $bundle 'PowerMeterAdapter')
    Compress-Archive -Path (Join-Path $bundle 'PowerMeterAdapter\*') -DestinationPath (Join-Path $destination 'power-meter-adapter-win-x64.zip') -Force
    Copy-Item Install-PowerMeter.ps1 -Destination $destination -Force
} finally {
    Pop-Location
}
