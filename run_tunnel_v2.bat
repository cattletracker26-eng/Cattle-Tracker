@echo off
echo ==========================================
echo Starting Remote Tunnel (Method 2: Serveo)
echo ==========================================
echo Pinggy was asking for a password, so let's try 'Serveo.net'.
echo It is usually more friendly.
echo.
echo If it asks "Are you sure...", type "yes" and Enter.
echo.
echo Your SHARED URL will look like: 
echo 'Forwarding TCP traffic from serveo.net:12345'
echo.

ssh -o ServerAliveInterval=60 -R 0:localhost:5055 serveo.net

pause
