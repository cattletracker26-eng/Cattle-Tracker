# Quick Setup Guide

## Step 1: Install Node.js
Download and install Node.js from [nodejs.org](https://nodejs.org/) (v14 or higher)

## Step 2: Install Dependencies
Open a terminal in the `st901_bridge` folder and run:
```bash
npm install
```

## Step 3: Start the Server
```bash
npm start
```

You should see:
```
==================================================
🚀 ST-901 Bridge Server Started
📡 Listening on port 5055
🌐 Accessible at: 0.0.0.0:5055
📝 Waiting for tracker connections...
==================================================
```

## Step 4: Expose to Internet (Choose One)

### Option A: ngrok (Easiest - Free)
1. Download ngrok from [ngrok.com/download](https://ngrok.com/download)
2. Extract and add to your PATH, or run from the folder
3. In a new terminal, run:
   ```bash
   ngrok tcp 5055
   ```
4. Copy the forwarding address (e.g., `0.tcp.ngrok.io:12345`)
5. Configure your ST-901 tracker with this address

### Option B: Port Forwarding
1. Find your local IP: `ipconfig` (Windows) or `ifconfig` (Mac/Linux)
2. Configure your router to forward port 5055 to your computer
3. Find your public IP: visit [whatismyip.com](https://whatismyip.com)
4. Configure your ST-901 tracker with your public IP and port 5055

## Step 5: Test
1. Use the simulator: `npm test` (in another terminal)
2. Or wait for your physical tracker to connect
3. Check your Flutter app - trackers should appear on the map!

## Troubleshooting
- **Port in use?** Change PORT in index.js or use: `PORT=5056 npm start`
- **Firebase error?** Check that `serviceAccountKey.json` exists and is valid
- **No connection?** Check Windows Firewall allows port 5055
