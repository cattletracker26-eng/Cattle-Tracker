@echo off
echo ========================================
echo Starting pinggy.io TCP Tunnel
echo ========================================
echo.
echo Make sure your bridge server is running first!
echo (Run 'npm start' in another terminal)
echo.
echo Press any key to start the tunnel...
pause >nul
echo.
echo Connecting to pinggy.io...
echo.

ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io

pause
