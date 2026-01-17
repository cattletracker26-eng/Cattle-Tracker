# How to Use pinggy.io - Free TCP Tunnel (No Credit Card!)

pinggy.io is a **completely free** alternative to ngrok that doesn't require a credit card or account.

## Step 1: Install SSH Client (if needed)

pinggy.io uses SSH tunneling. Windows 10/11 comes with OpenSSH built-in, so you likely already have it!

**Check if you have SSH:**
```powershell
ssh -V
```

If you see a version number, you're good to go! If not, you can install OpenSSH from Windows Settings.

## Step 2: Start Your Bridge Server First

**Terminal 1** - Start the bridge server:
```powershell
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
npm start
```

Keep this terminal open!

## Step 3: Create TCP Tunnel with pinggy.io

**Terminal 2** (NEW terminal) - Run this command:

```powershell
ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io
```

**What this does:**
- `-p 443` - Uses port 443 (works through most firewalls)
- `-R0:localhost:5055` - Forwards remote port to your local port 5055
- `tcp@a.pinggy.io` - pinggy.io's TCP tunnel server

## Step 4: What You'll See

After running the command, you'll see something like:

```
Hello user. Welcome to Pinggy.io!
Tunnels established:
  tcp://abc123.tcp.a.pinggy.io:12345
```

**Important information:**
- **Server**: `abc123.tcp.a.pinggy.io` (your address will be different)
- **Port**: `12345` (your port will be different)
- **Keep this terminal open!** Closing it will stop the tunnel

## Step 5: Configure Your ST-901 Tracker

Use the address from Step 4:
- **Server**: `abc123.tcp.a.pinggy.io` (from the output)
- **Port**: `12345` (from the output)

## Alternative: Using pinggy.io Web Interface

If SSH doesn't work, you can also use pinggy.io's web interface:

1. Visit: **https://pinggy.io/**
2. Click "Start Free Tunnel"
3. Select "TCP" protocol
4. Enter local port: `5055`
5. Copy the provided address

## Quick Reference

```powershell
# Start bridge server (Terminal 1)
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
npm start

# Start pinggy tunnel (Terminal 2)
ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io
```

## Troubleshooting

### ❌ "ssh: command not found"
**Solution**: Install OpenSSH from Windows Settings → Apps → Optional Features → Add OpenSSH Client

### ❌ Connection refused
**Solution**: 
- Make sure your bridge server is running first (Terminal 1)
- Check that port 5055 is correct
- Try: `ssh -p 443 -R0:localhost:5055 -v tcp@a.pinggy.io` (verbose mode for debugging)

### ❌ Can't connect to pinggy.io
**Solution**: 
- Check your internet connection
- Some networks block SSH (port 443). Try using the web interface instead

## Important Notes

✅ **Completely free** - No credit card, no account needed
✅ **No time limits** - Use as long as you need
⚠️ **Keep terminal open** - Don't close the SSH session
⚠️ **URL changes** - Each time you restart, you get a new URL (unless you use a custom subdomain)
