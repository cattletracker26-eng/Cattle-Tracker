# 🎯 Complete Setup Guide - ST-901 Tracker Integration

Follow these steps **in order** to get your ST-901 tracker working with your Flutter app.

---

## ✅ STEP 1: Start the Bridge Server

**Open Terminal 1** (PowerShell or Command Prompt):

```powershell
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
npm start
```

**Expected Output:**
```
==================================================
🚀 ST-901 Bridge Server Started
📡 Listening on port 5055
🌐 Accessible at: 0.0.0.0:5055
📝 Waiting for tracker connections...
==================================================
```

**✅ Keep this terminal open!** The server must stay running.

---

## ✅ STEP 2: Test Locally with Simulator

**Open Terminal 2** (NEW terminal - keep Terminal 1 running):

```powershell
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
npm test
```

**Expected Output:**
- Terminal 1 (server) should show:
  ```
  [timestamp] Tracker connected: ::1:xxxxx
  [timestamp] Received from ::1:xxxxx: *HQ,9170851897,V1,...
  [timestamp] ✓ Updated Tracker 9170851897: 7.865000, 125.054000 (Speed: 10.5 km/h)
  ```

- Terminal 2 (simulator) should show:
  ```
  Connected to bridge at 127.0.0.1:5055
  Sending: *HQ,9170851897,V1,...
  ```

**✅ Check your Flutter app:**
- Open the map screen
- You should see an **orange GPS marker** moving on the map
- This confirms the server → Firestore → Flutter connection works!

**Press Ctrl+C in Terminal 2 to stop the simulator** (keep Terminal 1 running)

---

## ✅ STEP 3: Set Up pinggy.io Tunnel

**In Terminal 2** (same terminal, or open a new one):

```powershell
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
.\start_pinggy.bat
```

**OR run directly:**
```powershell
ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io
```

**Expected Output:**
```
Hello user. Welcome to Pinggy.io!
Tunnels established:
  tcp://abc123.tcp.a.pinggy.io:12345
```

**⚠️ Important:**
- **First time**: SSH will ask "Are you sure you want to continue connecting?" - Type `yes` and press Enter
- **Copy the address**: `abc123.tcp.a.pinggy.io` and port `12345` (your numbers will be different)
- **Keep this terminal open!** Closing it stops the tunnel

**✅ You now have:**
- Terminal 1: Bridge server running
- Terminal 2: pinggy.io tunnel active
- Public address: `abc123.tcp.a.pinggy.io:12345` (your address)

---

## ✅ STEP 4: Configure Your ST-901 Tracker

You need to configure your physical ST-901 tracker to connect to the pinggy.io address.

### Method 1: SMS Command (if supported)

Send SMS to your tracker's SIM card:
```
SERVER,abc123.tcp.a.pinggy.io,12345#
```
(Replace with your actual pinggy.io address and port)

### Method 2: Configuration Software

1. Download Sinotrack configuration software (if available)
2. Connect tracker via USB or configure via web interface
3. Set these values:
   - **Server IP/Domain**: `abc123.tcp.a.pinggy.io` (your pinggy address)
   - **Port**: `12345` (your pinggy port)
   - **Protocol**: TCP
   - **Data Format**: H02
   - **Report Interval**: Set as needed (e.g., every 30 seconds)

### Method 3: Web Platform

If your tracker has a web configuration platform:
- Log in to the platform
- Navigate to Server Settings
- Enter the pinggy.io address and port
- Save settings

---

## ✅ STEP 5: Verify Tracker Connection

**Watch Terminal 1** (bridge server):

When your tracker connects, you should see:
```
[timestamp] Tracker connected: [IP address]
[timestamp] Received from [IP]: *HQ,[TRACKER_ID],V1,...
[timestamp] ✓ Updated Tracker [TRACKER_ID]: [lat], [lng] (Speed: X km/h)
```

**Check Firestore:**
1. Go to Firebase Console: https://console.firebase.google.com
2. Select your project
3. Go to Firestore Database
4. Check the `trackers` collection
5. You should see a document with your tracker ID containing:
   - `latitude`: GPS latitude
   - `longitude`: GPS longitude
   - `speed`: Speed in km/h
   - `heading`: Direction
   - `lastUpdate`: Timestamp

**Check Flutter App:**
1. Open your Flutter app
2. Go to the Map screen
3. You should see:
   - **Orange GPS markers** for each connected tracker
   - Markers updating in real-time as trackers move
   - Click markers to see tracker ID

---

## ✅ STEP 6: Test End-to-End

### Test Checklist:

- [ ] Bridge server is running (Terminal 1)
- [ ] pinggy.io tunnel is active (Terminal 2)
- [ ] ST-901 tracker is configured with pinggy.io address
- [ ] Tracker appears in server logs (Terminal 1)
- [ ] Tracker data appears in Firestore
- [ ] Tracker marker appears on Flutter app map
- [ ] Tracker location updates in real-time

---

## 🔧 Troubleshooting

### ❌ Tracker not connecting

**Check:**
1. Is bridge server running? (Check Terminal 1)
2. Is pinggy.io tunnel active? (Check Terminal 2)
3. Is tracker configured correctly?
   - Server address matches pinggy.io output exactly
   - Port number is correct
   - Protocol is TCP
4. Check Windows Firewall:
   - Allow port 5055 through firewall
   - Or temporarily disable firewall to test

**Test connection:**
```powershell
# Test if port 5055 is listening
netstat -an | findstr 5055
```

### ❌ No data in Firestore

**Check:**
1. Server console for error messages
2. Firebase service account key is valid (`serviceAccountKey.json`)
3. Firestore is enabled in Firebase Console
4. Internet connection is working

### ❌ pinggy.io connection fails

**Try:**
1. Check internet connection
2. Some networks block SSH - try different network
3. Use verbose mode: `ssh -p 443 -R0:localhost:5055 -v tcp@a.pinggy.io`
4. Alternative: Use router port forwarding instead

### ❌ Flutter app not showing trackers

**Check:**
1. Firestore has tracker data (verify in Firebase Console)
2. Flutter app is connected to same Firebase project
3. Check app logs for errors
4. Restart Flutter app

---

## 📊 Monitoring Your Trackers

### Server Logs (Terminal 1)
- Shows all connections and data updates
- Monitor for errors or connection issues

### Firestore Console
- View all tracker data
- Check last update timestamps
- Verify data structure

### Flutter App
- Real-time map view
- Tracker locations
- Click markers for details

---

## 🎉 Success Indicators

You'll know everything is working when:

1. ✅ Terminal 1 shows regular updates: `✓ Updated Tracker [ID]: [lat], [lng]`
2. ✅ Firestore `trackers` collection has documents with location data
3. ✅ Flutter app map shows orange GPS markers
4. ✅ Markers move/update in real-time
5. ✅ Tracker data includes speed, heading, and timestamps

---

## 🔄 Daily Usage

**To use the system daily:**

1. **Start Terminal 1**: `cd st901_bridge && npm start`
2. **Start Terminal 2**: `cd st901_bridge && .\start_pinggy.bat`
3. **Copy new pinggy.io address** (if URL changed)
4. **Update tracker config** if address changed
5. **Monitor Terminal 1** for tracker connections

**Note:** pinggy.io URLs change each time you restart. You may need to update tracker config if you restart the tunnel.

---

## 🚀 Next Steps (Optional Enhancements)

Once everything is working, consider:

1. **Link trackers to cattle** - Assign specific trackers to cattle for automatic location updates
2. **Set up alerts** - Get notifications when cattle leave geofence
3. **Tracking history** - View historical movement paths
4. **Multiple trackers** - Add more ST-901 trackers
5. **Auto-start scripts** - Create scripts to auto-start server and tunnel

---

## 📝 Quick Command Reference

```powershell
# Terminal 1: Start server
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
npm start

# Terminal 2: Start pinggy tunnel
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
.\start_pinggy.bat

# Terminal 3: Test with simulator (optional)
cd "C:\Users\andre\OneDrive\Desktop\Cattle Tracker\st901_bridge"
npm test
```

---

**Ready to start? Let's begin with Step 1!** 🚀
