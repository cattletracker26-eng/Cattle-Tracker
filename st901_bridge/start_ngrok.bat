@echo off
echo ========================================
echo Starting ngrok for ST-901 Bridge Server
echo ========================================
echo.
echo NOTE: If ngrok asks for credit card, use pinggy.io instead!
echo Run: start_pinggy.bat
echo.
echo Press any key to continue with ngrok...
pause >nul
echo.

REM Try ngrok directly first
ngrok tcp 5055 2>nul

REM If that fails, use full path
if errorlevel 1 (
    echo Using full path to ngrok...
    "%LOCALAPPDATA%\Microsoft\WindowsApps\ngrok.exe" tcp 5055
)
