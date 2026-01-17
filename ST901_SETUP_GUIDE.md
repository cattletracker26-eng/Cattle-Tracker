# Sinotrack ST-901 GPS Tracker Setup Guide
## For Cattle Tracker Application (Philippines)

This guide explains how to configure your Sinotrack ST-901 GPS tracker to send location data to the Cattle Tracker application.

---

## Prerequisites

Before you begin, make sure you have:

1. ✅ **Sinotrack ST-901 GPS Tracker** - with a working SIM card inserted
2. ✅ **Active SIM Card** - with mobile data enabled (prepaid load or postpaid plan)
3. ✅ **A phone** - to send SMS commands to the tracker
4. ✅ **The tracker's phone number** - the number of the SIM card inside the tracker

---

## Step 1: Know Your Tracker's Default Password

The ST-901 tracker uses a **4-digit password** for all SMS commands.

| Default Password | Status |
|------------------|--------|
| `0000` | Most common default |
| `5555` | Alternative default |

> [!NOTE]
> If neither password works, the previous owner may have changed it. You may need to factory reset the device.

---

## Step 2: Test if Your Tracker is Working

Send this SMS to your **tracker's SIM card number**:

```
RCONF
```

**Expected Response:** The tracker should reply with its current configuration, including device ID, password, IP, port, and APN settings.

If you don't receive a reply within 2 minutes:
- Check if the SIM card has signal
- Check if the SIM card has credit/load
- Make sure the tracker is powered on (LED should be blinking)

---

## Step 3: Set the APN (Access Point Name)

The APN allows the tracker to connect to the internet. Choose based on your SIM card carrier:

### For Globe SIM:
```
8030000 internet.globe.com.ph
```

### For Smart SIM:
```
8030000 smartlte
```

### For TNT (Talk 'N Text) SIM:
```
8030000 internet
```

### For DITO SIM:
```
8030000 internet.dito.ph
```

**How to send:**
1. Open your phone's **Messages** app
2. Create a **new message**
3. In the "To" field, enter the **tracker's phone number** (the SIM inside the tracker)
4. In the message body, type the command exactly as shown above (no extra spaces)
5. Tap **Send**

**Expected Response:** `SET OK`

> [!IMPORTANT]
> Replace `0000` with `5555` if that's your tracker's password.
> Example for Smart SIM with password 5555: `8035555 smartlte`

---

## Step 4: Set the Server IP and Port

This tells the tracker where to send GPS data.

### Command Format:
```
8040000 [SERVER_ADDRESS] [PORT]
```

### Current Server Address:
> [!CAUTION]
> The server address changes every time the tunnel is restarted. 
> Get the latest address from your administrator.

**Example Command (replace with actual address):**
```
8040000 jfkkr-103-62-152-164.a.free.pinggy.link 43001
```

**How to send:**
1. Open your phone's **Messages** app
2. Create a **new message**
3. In the "To" field, enter the **tracker's phone number**
4. In the message body, type: `8040000 [server_address] [port]`
5. Tap **Send**

**Expected Response:** `SET OK`

---

## Step 5: Verify Your Settings

Send this SMS to confirm everything is configured correctly:

```
RCONF
```

**What to check in the response:**
- **IP:** Should show the server address you set
- **PORT:** Should show the port number (e.g., 43001)
- **APN:** Should show your carrier's APN

---

## Step 6: Test the Connection

Once configured, the tracker will automatically start sending GPS data. To verify:

1. Make sure the tracker has GPS signal (place it outdoors or near a window)
2. Wait 1-2 minutes for it to acquire satellite lock
3. Check the Cattle Tracker app - the device should appear on the map

---

## Complete SMS Command Reference

| Command | Description | Example |
|---------|-------------|---------|
| `RCONF` | Check current configuration | `RCONF` |
| `803[PASSWORD] [APN]` | Set APN | `8030000 smartlte` |
| `804[PASSWORD] [IP] [PORT]` | Set server IP and port | `8040000 example.com 43001` |
| `666` | Get current GPS location via SMS | `666` |
| `RESTART` | Restart the tracker | `RESTART` |

---

## Troubleshooting

### "No response from tracker"
- Check if the SIM card has load/credit
- Check if the SIM card has signal
- Make sure you're sending to the correct phone number
- Try the alternate password (0000 or 5555)

### "Invalid password" response
- Try the other default password
- If changed, contact the previous owner or factory reset

### "SET FAIL" response
- Check if the command format is correct
- Make sure there's exactly one space between each part of the command
- Verify the APN name is correct for your carrier

### Tracker not appearing in app
- Send `666` to get current location via SMS (confirms GPS is working)
- Check if the server address and port are correct with `RCONF`
- Make sure the bridge server is running
- Make sure the tunnel is active and hasn't expired

---

## Philippines Carrier APN Quick Reference

| Carrier | APN |
|---------|-----|
| Globe | `internet.globe.com.ph` |
| Smart | `smartlte` |
| TNT | `internet` |
| DITO | `internet.dito.ph` |

---

## LED Indicator Guide

| LED Pattern | Meaning |
|-------------|---------|
| Slow blink (3 sec) | Normal operation, GPS locked |
| Fast blink (1 sec) | Searching for GPS signal |
| Solid on | No GSM signal |
| Off | Device powered off or dead battery |

---

## Contact & Support

For questions or issues with the Cattle Tracker system, contact your system administrator.

---

*Last updated: January 2026*
