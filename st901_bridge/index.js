// ST-901 Bridge Server
const net = require('net');
const admin = require('firebase-admin');

const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

const PORT = process.env.PORT || 5055;

const server = net.createServer((socket) => {
    const clientAddress = `${socket.remoteAddress}:${socket.remotePort}`;
    console.log(`[${new Date().toISOString()}] Tracker connected: ${clientAddress}`);

    let buffer = '';

    socket.on('data', async (data) => {
        buffer += data.toString();
        
        // Process complete messages (ending with #)
        const messages = buffer.split('#');
        buffer = messages.pop() || ''; // Keep incomplete message in buffer

        for (const msg of messages) {
            let message = msg.trim();
            if (!message) continue;

            // Ensure message starts with * and ends with #
            if (!message.startsWith('*')) {
                // Try to find * in the message
                const starIndex = message.indexOf('*');
                if (starIndex >= 0) {
                    message = message.substring(starIndex);
                } else {
                    console.log(`[${new Date().toISOString()}] ⚠ Skipping invalid message (no *): ${message}`);
                    continue;
                }
            }
            if (!message.endsWith('#')) {
                message += '#';
            }

            console.log(`[${new Date().toISOString()}] Received from ${clientAddress}: ${message}`);

            try {
                const parsed = parseH02(message);
                if (parsed) {
                    // Update a global 'trackers' collection. 
                    // The Flutter app will link cattle to these tracker IDs.
                    await db.collection('trackers').doc(parsed.id).set({
                        latitude: parsed.lat,
                        longitude: parsed.lng,
                        speed: parsed.speed,
                        heading: parsed.heading,
                        lastUpdate: admin.firestore.FieldValue.serverTimestamp(),
                        connected: true,
                    }, { merge: true });
                    console.log(`[${new Date().toISOString()}] ✓ Updated Tracker ${parsed.id}: ${parsed.lat.toFixed(6)}, ${parsed.lng.toFixed(6)} (Speed: ${parsed.speed} km/h)`);
                } else {
                    console.log(`[${new Date().toISOString()}] ⚠ Invalid message format: ${message}#`);
                }
            } catch (e) {
                console.error(`[${new Date().toISOString()}] ✗ Error parsing/writing:`, e.message);
            }
        }
    });

    socket.on('error', (err) => {
        console.error(`[${new Date().toISOString()}] Socket error from ${clientAddress}:`, err.message);
    });

    socket.on('close', () => {
        console.log(`[${new Date().toISOString()}] Tracker disconnected: ${clientAddress}`);
    });

    socket.on('end', () => {
        console.log(`[${new Date().toISOString()}] Tracker connection ended: ${clientAddress}`);
    });
});

function parseH02(msg) {
    if (!msg.startsWith('*') || !msg.endsWith('#')) return null;
    const parts = msg.substring(1, msg.length - 1).split(',');
    if (parts.length < 10) return null;

    const id = parts[1];
    const latRaw = parts[5]; // DDMM.MMMM
    const latDir = parts[6];
    const lngRaw = parts[7]; // DDDMM.MMMM
    const lngDir = parts[8];
    const speed = parseFloat(parts[9]) || 0;
    const heading = parseFloat(parts[10]) || 0;

    return {
        id,
        lat: convertToDegree(latRaw, latDir),
        lng: convertToDegree(lngRaw, lngDir),
        speed,
        heading
    };
}

function convertToDegree(coord, dir) {
    if (!coord || coord === '') return 0;
    
    const dotIndex = coord.indexOf('.');
    if (dotIndex === -1) {
        console.error(`[convertToDegree] Invalid coordinate format (no dot): ${coord}`);
        return 0;
    }
    
    if (dotIndex < 2) {
        console.error(`[convertToDegree] Invalid coordinate format (dot too early): ${coord}`);
        return 0;
    }
    
    // Extract degrees (everything before MM)
    const degrees = parseInt(coord.substring(0, dotIndex - 2), 10);
    // Extract minutes (MM.MMMM - includes the dot and fractional part)
    const minutes = parseFloat(coord.substring(dotIndex - 2));
    
    if (isNaN(degrees) || isNaN(minutes)) {
        console.error(`[convertToDegree] Failed to parse: ${coord} -> degrees: ${degrees}, minutes: ${minutes}`);
        return 0;
    }
    
    let decimal = degrees + (minutes / 60);
    if (dir === 'S' || dir === 'W') decimal = -decimal;
    return decimal;
}

server.listen(PORT, '0.0.0.0', () => {
    console.log('='.repeat(50));
    console.log(`🚀 ST-901 Bridge Server Started`);
    console.log(`📡 Listening on port ${PORT}`);
    console.log(`🌐 Accessible at: 0.0.0.0:${PORT}`);
    console.log(`📝 Waiting for tracker connections...`);
    console.log('='.repeat(50));
    console.log('\n💡 To expose this server to the internet:');
    console.log('   Option 1: Use pinggy.io (FREE, no credit card):');
    console.log('      ssh -p 443 -R0:localhost:5055 tcp@a.pinggy.io');
    console.log('      Or run: start_pinggy.bat');
    console.log('   Option 2: Use ngrok: ngrok tcp 5055');
    console.log('   Option 3: Configure router port forwarding');
    console.log('\n⚠️  Press Ctrl+C to stop the server\n');
});

// Handle graceful shutdown
process.on('SIGINT', () => {
    console.log('\n\n🛑 Shutting down server...');
    server.close(() => {
        console.log('✓ Server closed');
        process.exit(0);
    });
});

process.on('SIGTERM', () => {
    console.log('\n\n🛑 Shutting down server...');
    server.close(() => {
        console.log('✓ Server closed');
        process.exit(0);
    });
});
