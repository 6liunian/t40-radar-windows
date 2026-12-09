param([switch]$InstallDevices)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$python = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python)) {
    & py -3.12 -m venv (Join-Path $PSScriptRoot '.venv')
    if ($LASTEXITCODE -ne 0) { throw 'Install Python 3.12 x64 including Tk and the py launcher first.' }
}
& $python tools\check_deployment.py
if ($LASTEXITCODE -ne 0) { throw 'Deployment resources are missing or corrupted.' }
& $python -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw 'Python dependency installation failed.' }
if ($InstallDevices) {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'desktop\device_setup.ps1') -Mode Install -AppPath $python
    if ($LASTEXITCODE -eq 3010) { Write-Output 'Restart Windows before running the application.'; exit 3010 }
    if ($LASTEXITCODE -ne 0) { throw 'Device setup failed. Run this script as administrator and inspect C:\ProgramData\T40Radar\device-setup.log.' }
}
Write-Output 'Ready. Run: .\.venv\Scripts\python.exe desktop\app.py'
