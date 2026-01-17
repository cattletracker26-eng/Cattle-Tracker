# How to Use ngrok - Step by Step

## Step 1: Download ngrok

1. Go to: **https://ngrok.com/download**
2. Download the **Windows** version (ZIP file)
3. Extract the ZIP file anywhere (e.g., `C:\ngrok\` or `C:\Users\andre\Downloads\ngrok\`)
4. You'll have an `ngrok.exe` file

## Step 2: Run ngrok

You have **two options**:

### Option A: Run from ngrok folder (Easiest)

1. **Navigate to where you extracted ngrok**:
   - Open File Explorer
   - Go to the folder where you extracted ngrok (e.g., `C:\ngrok\`)
   - Hold `Shift` and right-click in the folder
   - Select **"Open PowerShell window here"** or **"Open terminal here"**

2. **Run the command**:
   ```bash
   .\ngrok.exe tcp 5055
   ```
   Or just:
   ```bash
   ngrok tcp 5055
   ```

### Option B: Add ngrok to PATH (Advanced)

1. **Add ngrok to your PATH**:
   - Copy `ngrok.exe` to a folder like `C:\ngrok\`
   - Add `C:\ngrok\` to your Windows PATH environment variable
   - Then you can run `ngrok tcp 5055` from anywhere

2. **Or use full path**:
   ```bash
   C:\ngrok\ngrok.exe tcp 5055
   ```

## Step 3: What You'll See

After running the command, you'll see something like:

```
ngrok                                                                            

Session Status                online
Account                       Your Name (Plan: Free)
Version                       3.x.x
Region                        United States (us)
Latency                       45ms
Web Interface                 http://127.0.0.1:4040
Forwarding                    tcp://0.tcp.ngrok.io:12345 -> localhost:5055

Connections                   ttl     opn     rt1     rt5     p50     p90
                              0       0       0.00    0.00    0.00    0.00
```

**Important**: 
- **Forwarding address**: `0.tcp.ngrok.io:12345` (your numbers will be different)
- **Keep this terminal open!** Closing it will stop ngrok
- The URL changes each time you restart ngrok

## Step 4: Configure Your ST-901 Tracker

Use the forwarding address from Step 3:
- **Server**: `0.tcp.ngrok.io` (or whatever domain ngrok shows)
- **Port**: `12345` (or whatever port ngrok shows)

## Quick Reference

```bash
# Navigate to ngrok folder
cd C:\path\to\ngrok

# Start ngrok
ngrok tcp 5055

# Or use full path from anywhere
C:\path\to\ngrok\ngrok.exe tcp 5055
```

## Important Notes

⚠️ **Keep ngrok running**: Don't close the terminal while using it
⚠️ **URL changes**: Each time you restart ngrok, you get a new URL
⚠️ **Free tier limits**: Free ngrok has connection limits, but fine for testing
