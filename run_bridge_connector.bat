@echo off
set "NGROK_EXE=C:\Users\andre\AppData\Local\Microsoft\WindowsApps\ngrok.exe"

echo Starting Ngrok Bridge for Cattle Tracker...
echo Streaming to localhost:5055
echo.
echo ==========================================
echo If you see an error about "authtoken", please sign up at dashboard.ngrok.com
echo and run the config command they give you.
echo ==========================================
echo.

"%NGROK_EXE%" tcp 5055

echo.
echo ==========================================
echo Ngrok has stopped.
echo ==========================================
pause
