@echo off
echo ==========================================
echo Starting Pinggy.io TCP Tunnel
echo ==========================================
echo.
echo If it asks "Are you sure...", type "yes" and Enter.
echo.
echo Your PUBLIC IP and PORT will appear below.
echo Look for something like: 'tcp://a.pinggy.io:12345'
echo.

ssh -p 443 -o StrictHostKeyChecking=no -R0:localhost:5055 tcp@a.pinggy.io

pause
