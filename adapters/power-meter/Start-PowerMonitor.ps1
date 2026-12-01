$ErrorActionPreference = 'Stop'
$adapter = $null
$agent = $null
try {
    $adapter = Start-Process -FilePath (Join-Path $PSScriptRoot 'PowerMeterAdapter.exe') -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru
    $agent = Start-Process -FilePath (Join-Path $PSScriptRoot 'agent\bin\agent.exe') -ArgumentList 'run','agent.cfg' -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru
    Write-Output 'MTConnect running at http://localhost:5000. Press Ctrl+C to stop.'
    while (-not $adapter.HasExited -and -not $agent.HasExited) { Start-Sleep -Milliseconds 250 }
    throw 'The adapter or Agent exited. Check the Agent log and port availability.'
} finally {
    foreach ($process in @($agent, $adapter)) {
        if ($process -and -not $process.HasExited) { Stop-Process -InputObject $process }
    }
}
