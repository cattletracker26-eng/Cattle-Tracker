@echo off
echo ==========================================
echo Starting Remote Tunnel (Method 3: Pinggy + Key Fix)
echo ==========================================
echo.
echo Step 1: Checking for SSH Key...
if not exist "%USERPROFILE%\.ssh\id_rsa" (
    echo Key not found. Generating one now...
    if not exist "%USERPROFILE%\.ssh" mkdir "%USERPROFILE%\.ssh"
    ssh-keygen -t rsa -b 4096 -f "%USERPROFILE%\.ssh\id_rsa" -N ""
    echo Key generated!
) else (
    echo Key found. Skipping generation.
)

echo.
echo Step 2: Starting Tunnel...
echo.
echo If it asks "Are you sure...", type "yes" and Enter.
echo.
echo Your PUBLIC IP and PORT will appear below.
echo Look for something like: 'tcp://a.pinggy.io:12345'
echo.

ssh -o StrictHostKeyChecking=no -p 443 -R0:127.0.0.1:5055 a.pinggy.io

pause
