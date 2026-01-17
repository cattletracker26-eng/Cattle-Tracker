# ST-901 Bridge Server - Local Setup

This bridge server connects Sinotrack ST-901 GPS trackers to your Firebase Firestore database, enabling real-time tracking in your Flutter app.

## Prerequisites

1. **Node.js** (v14 or higher) - [Download here](https://nodejs.org/)
2. **Firebase Service Account Key** - Already included as `serviceAccountKey.json`
3. **Internet connection** - For Firebase access and exposing the server

## Quick Start

### 1. Install Dependencies

```bash
cd st901_bridge
npm install
```

### 2. Start the Server

```bash
npm start
```

You should see:
```
Bridge server listening on port 5055
```

The server is now running locally and listening for tracker connections.

## Exposing Your Local Server to the Internet

Since ST-901 trackers need to connect from the internet, you have two options:

### Option A: Using ngrok (Recommended - Free, No Credit Card)

1. **Download ngrok**: [https://ngrok.com/download](https://ngrok.com/download)

2. **Start your bridge server** (in one terminal):
   ```bash
   npm start
   ```

3. **Expose it with ngrok** (in another terminal):
   ```bash
   ngrok tcp 5055
   ```

4. **Copy the forwarding address** - ngrok will show something like:
   ```
   Forwarding  tcp://0.tcp.ngrok.io:12345 -> localhost:5055
   ```

5. **Configure your ST-901 tracker**:
   - **Server IP**: `0.tcp.ngrok.io` (or the domain shown)
   - **Port**: `12345` (the port shown by ngrok)
   - **Protocol**: TCP

**Note**: The ngrok URL changes each time you restart ngrok (unless you have a paid account). You'll need to update your tracker configuration each time.

### Option B: Router Port Forwarding

If you have access to your router:

1. **Find your local IP address**:
   - Windows: `ipconfig` (look for IPv4 Address)
   - Mac/Linux: `ifconfig` or `ip addr`

2. **Configure port forwarding** on your router:
   - External Port: `5055` (or any available port)
   - Internal IP: Your computer's local IP
   - Internal Port: `5055`
   - Protocol: TCP

3. **Find your public IP**:
   - Visit [whatismyip.com](https://whatismyip.com)

4. **Configure your ST-901 tracker**:
   - **Server IP**: Your public IP address
   - **Port**: `5055` (or the external port you configured)
   - **Protocol**: TCP

**Note**: Your public IP may change if you don't have a static IP. Consider using a dynamic DNS service.

## Testing Locally

You can test the server without a physical tracker using the included simulator:

```bash
node simulate_tracker.js
```

This will send test GPS data to your local server.

## ST-901 Tracker Configuration

Configure your ST-901 tracker using SMS commands or the configuration software:

**SMS Command Format** (if supported):
```
SERVER,<IP>,<PORT>#
```

**Example**:
```
SERVER,0.tcp.ngrok.io,12345#
```

Or use the Sinotrack configuration software to set:
- Server IP/domain
- Port number
- Protocol: TCP
- Data format: H02

## Troubleshooting

### Server won't start
- Check if port 5055 is already in use: `netstat -an | findstr 5055` (Windows) or `lsof -i :5055` (Mac/Linux)
- Make sure `serviceAccountKey.json` exists and is valid

### Tracker not connecting
- Verify the server is running and accessible
- Check firewall settings (allow port 5055)
- Test with `simulate_tracker.js` first
- Check ngrok status if using ngrok

### No data in Firestore
- Check Firebase service account permissions
- Verify Firestore is enabled in Firebase Console
- Check server console for error messages

## Server Logs

The server logs all connections and data:
- `Tracker connected: <IP>` - When a tracker connects
- `Received: <message>` - Raw data from tracker
- `Updated Tracker: <ID> -> <lat>, <lng>` - Successful Firestore update

## Running in Background (Windows)

To run the server in the background on Windows, you can use `pm2`:

```bash
npm install -g pm2
pm2 start index.js --name st901-bridge
pm2 save
pm2 startup
```

## Security Notes

⚠️ **Important**: 
- Keep your `serviceAccountKey.json` file secure and never commit it to public repositories
- The server currently accepts connections from any IP address
- Consider adding authentication/IP whitelisting for production use
