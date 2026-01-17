# 🎯 Your Next Steps - ST-901 Integration Action Plan

## Phase 1: Setup & Testing (Do This First) ✅

### Step 1: Install Dependencies
```bash
cd st901_bridge
npm install
```
**Expected result**: Creates `node_modules` folder with dependencies

---

### Step 2: Test Server Locally
```bash
npm start
```
**Expected result**: You should see:
```
==================================================
🚀 ST-901 Bridge Server Started
📡 Listening on port 5055
🌐 Accessible at: 0.0.0.0:5055
📝 Waiting for tracker connections...
==================================================
```

**Keep this terminal open!** The server must stay running.

---

### Step 3: Test with Simulator
Open a **NEW terminal** (keep the server running) and run:
```bash
cd st901_bridge
npm test
```

**Expected result**: 
- Simulator connects to server
- You see logs like: `✓ Updated Tracker 9170851897: 7.865000, 125.054000`
- Check your Flutter app - you should see an orange tracker marker on the map!

**✅ If this works, your server is functioning correctly!**

---

## Phase 2: Expose Server to Internet 🌐

### Option A: Using pinggy.io (Recommended - Free, No Credit Card!)

**pinggy.io is completely free and doesn't require a credit card!**

1. **Start your bridge server first** (Terminal 1):
   ```bash
   npm start
   ```

2. **Start pinggy tunnel** (Terminal 2 - NEW terminal):
   ```bash
   ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io
   ```
   
   Or use the helper script:
   ```bash
   .\start_pinggy.bat
   ```

3. **Copy the forwarding address**:
   - pinggy.io will show something like:
     ```
     tcp://abc123.tcp.a.pinggy.io:12345
     ```
   - **Write down**: `abc123.tcp.a.pinggy.io` and `12345`

**Alternative: Using ngrok** (if you prefer, but may require credit card):
   ```bash
   ngrok tcp 5055
   ```

4. **Important**: 
   - Keep ngrok running (don't close the terminal)
   - The URL changes each time you restart ngrok
   - You'll need to update your tracker config each time

### Option B: Router Port Forwarding

1. **Find your local IP**:
   ```bash
   ipconfig
   ```
   Look for "IPv4 Address" (e.g., `192.168.1.100`)

2. **Configure router**:
   - Access router admin (usually `192.168.1.1` or `192.168.0.1`)
   - Set up port forwarding:
     - External Port: `5055`
     - Internal IP: Your computer's IP (from step 1)
     - Internal Port: `5055`
     - Protocol: TCP

3. **Find your public IP**:
   - Visit: https://whatismyip.com
   - **Write down** your public IP

---

## Phase 3: Configure ST-901 Tracker 📱

### Method 1: SMS Commands (if supported)
Send SMS to your tracker SIM card:
```
SERVER,0.tcp.ngrok.io,12345#
```
(Replace with your actual ngrok address or public IP)

### Method 2: Configuration Software
1. Download Sinotrack configuration software
2. Connect tracker via USB or configure via SMS
3. Set:
   - **Server IP/Domain**: `0.tcp.ngrok.io` (or your public IP)
   - **Port**: `12345` (or `5055` if using port forwarding)
   - **Protocol**: TCP
   - **Data Format**: H02

### Method 3: Web Platform (if tracker has one)
- Log into your tracker's web platform
- Update server settings with the address from Phase 2

---

## Phase 4: Verify Connection ✅

1. **Check server logs**: You should see:
   ```
   [timestamp] Tracker connected: [IP address]
   [timestamp] Received from [IP]: *HQ,...
   [timestamp] ✓ Updated Tracker [ID]: [lat], [lng]
   ```

2. **Check Flutter app**: 
   - Open the map screen
   - You should see orange GPS markers for each connected tracker
   - Markers should update in real-time as trackers move

3. **Check Firestore**:
   - Go to Firebase Console → Firestore
   - Check the `trackers` collection
   - You should see documents with tracker IDs containing location data

---

## Phase 5: Link Trackers to Cattle (Optional Enhancement) 🔗

Currently, trackers appear separately on the map. To link them to specific cattle:

1. **Add trackerId field to cattle** when adding/editing cattle
2. **Update map** to show cattle at tracker location when linked
3. **Auto-update cattle location** when tracker sends data

**Would you like me to implement this feature?** It would allow you to:
- Assign a tracker to each cattle
- See cattle names instead of "Tracker [ID]"
- Automatically update cattle location from tracker data

---

## Troubleshooting 🔧

### ❌ "Port 5055 already in use"
**Solution**: 
```bash
# Change port in index.js or use:
set PORT=5056
npm start
```

### ❌ "Cannot find module 'firebase-admin'"
**Solution**: 
```bash
cd st901_bridge
npm install
```

### ❌ Tracker not connecting
**Check**:
- Is the server running? (Check terminal)
- Is ngrok running? (if using ngrok)
- Is Windows Firewall blocking port 5055?
- Did you configure the tracker with the correct address?

### ❌ No data in Firestore
**Check**:
- Server console for error messages
- Firebase service account key is valid
- Firestore is enabled in Firebase Console
- Internet connection is working

### ❌ ngrok/pinggy URL keeps changing
**Solution**: This is normal for free tunnels. Options:
- Use port forwarding instead (more stable)
- Update tracker config each time you restart the tunnel
- pinggy.io is free and doesn't require credit card!

---

## Quick Reference Commands 📝

```bash
# Start server
cd st901_bridge
npm start

# Test with simulator (in another terminal)
cd st901_bridge
npm test

# Expose with ngrok (in another terminal)
ngrok tcp 5055
```

---

## Current Status Checklist ☑️

- [ ] Node.js installed
- [ ] Dependencies installed (`npm install`)
- [ ] Server starts successfully
- [ ] Simulator test works
- [ ] ngrok/port forwarding configured
- [ ] ST-901 tracker configured
- [ ] Tracker connects to server
- [ ] Data appears in Firestore
- [ ] Trackers visible on Flutter app map
- [ ] Real-time updates working

---

## What's Next After Setup? 🚀

Once everything is working:

1. **Monitor your trackers** in the Flutter app
2. **Link trackers to cattle** (I can help implement this)
3. **Set up alerts** for geofence breaches
4. **View tracking history** (can add this feature)
5. **Optimize server** for production use

---

**Need help with any step?** Let me know which phase you're on and I'll assist!
