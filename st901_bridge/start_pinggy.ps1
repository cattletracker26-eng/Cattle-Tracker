# PowerShell script to start pinggy.io tunnel for ST-901 bridge server
# Usage: .\start_pinggy.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Starting pinggy.io TCP Tunnel" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Make sure your bridge server is running first!" -ForegroundColor Yellow
Write-Host "(Run 'npm start' in another terminal)" -ForegroundColor Yellow
Write-Host ""
Write-Host "Connecting to pinggy.io..." -ForegroundColor Green
Write-Host ""

ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io
