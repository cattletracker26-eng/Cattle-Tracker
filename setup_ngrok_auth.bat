@echo off
set "NGROK_EXE=C:\Users\andre\AppData\Local\Microsoft\WindowsApps\ngrok.exe"

echo.
echo ==========================================
echo       NGROK AUTHENTICATION SETUP
echo ==========================================
echo.
echo 1. Go to https://dashboard.ngrok.com/get-started/your-authtoken
echo 2. Sign up or Log in.
echo 3. Copy the "Authtoken" string (it starts with 2...).
echo.
set /p "TOKEN=Paste your Authtoken here: "

if "%TOKEN%"=="" (
    echo.
    echo No token entered! Exiting...
    pause
    exit /b
)

echo.
echo Running command: "%NGROK_EXE%" config add-authtoken %TOKEN%
"%NGROK_EXE%" config add-authtoken %TOKEN%

if %errorlevel% neq 0 (
    echo.
    echo !!! ERROR !!!
    echo Authentication failed. Please check the token and try again.
    echo.
) else (
    echo.
    echo ==========================================
    echo [SUCCESS] Authentication Saved!
    echo You can now run the 'run_bridge_connector.bat' file.
    echo ==========================================
)

pause
