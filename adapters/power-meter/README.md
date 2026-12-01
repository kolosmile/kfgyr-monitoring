# Three-phase power meter adapter

The Windows logger calculates calibrated readings. The adapter receives one
UTF-8 JSON object per UDP datagram on loopback port 7879 and forwards it over
SHDR on loopback TCP port 7878. Each object contains a UTC ISO 8601 timestamp
in `timestamp` and 12 numeric readings. The official Agent serves HTTP on
port 5000 and preserves observations with identical values at successive timestamps.

| IDs | Meaning |
| --- | --- |
| `I_L1`, `I_L2`, `I_L3`, `I_total` | RMS phase currents and their arithmetic sum in A |
| `U_L1`, `U_L2`, `U_L3`, `U_total` | RMS phase-to-neutral voltages and their arithmetic mean in V |
| `P_L1`, `P_L2`, `P_L3`, `P_total` | Phase and total active power in W |

The current sum is a derived indicator, and the voltage mean represents
the average phase-to-neutral voltage. A gap in readings causes the adapter
to publish `UNAVAILABLE` after roughly one second.

## Windows x64 installation

In the meter GUI, click **Install / verify MTConnect**. For a manual
installation, run this from PowerShell.

```powershell
$installer = Join-Path $env:TEMP 'Install-KFGYR-PowerMeter.ps1'
Invoke-WebRequest -UseBasicParsing 'https://github.com/kolosmile/kfgyr-monitoring/releases/download/power-meter-v0.1.0/Install-PowerMeter.ps1' -OutFile $installer
powershell.exe -NoProfile -ExecutionPolicy Bypass -File $installer
```

The installer verifies the SHA-256 digests of the adapter archive and the
official MTConnect cppagent v2.8.0.4 Windows x64 archive. Both components
are installed in the current user's local application data directory.
The GUI starts and stops both processes when live mode is toggled.

For standalone testing, the following command starts the two processes.
Keep its console open and press Ctrl+C to stop them. Run only one stack per
computer. A separate producer must send readings while using this command.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\KFGYR\PowerMeter\power-meter-v0.1.0\Start-PowerMonitor.ps1"
```

Register the Agent's meter-host URL in KFGYR, for example
`http://meter-host:5000`. From the monitoring server, check that the host
can be reached on TCP port 5000. Configure the Windows firewall for that
server if needed. The Agent offers `/probe` for the device model,
`/current` for latest observations and `/sample` for observation history.

## Build the release

On Windows x64 with Python 3.12, install `pyinstaller==6.16.0`, then run
`Build-PowerMeter.ps1 -OutputDirectory <directory>`. Publish the resulting
ZIP and `Install-PowerMeter.ps1` under the installer version tag. When
changing the installer or version, update the meter GUI's pinned release
and installer hash as well.
