# PowerShell script to start ngrok for ST-901 bridge server
# Usage: .\start_ngrok.ps1

Write-Host "Starting ngrok for ST-901 Bridge Server..." -ForegroundColor Green
Write-Host ""

# Try to use ngrok directly (if in PATH)
try {
    ngrok tcp 5055
} catch {
    # If not in PATH, use full path
    Write-Host "Using full path to ngrok..." -ForegroundColor Yellow
    & "$env:LOCALAPPDATA\Microsoft\WindowsApps\ngrok.exe" tcp 5055
}
