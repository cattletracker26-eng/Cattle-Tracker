const net = require('net');

// Configuration
const HOST = '127.0.0.1';
const PORT = 5055;
const TRACKER_ID = '9170851897'; // Example ID

// Helper to create H02 format message
// *HQ,ID,V1,Time,Status,Lat,Dir,Lng,Dir,Speed,Heading,Date,State#
// Format: DDMM.MMMM for latitude, DDDMM.MMMM for longitude
function createMessage(lat, lng) {
    // Convert decimal degrees to DDMM.MMMM format (latitude) or DDDMM.MMMM (longitude)
    const formatCoord = (val, isLongitude = false) => {
        const absVal = Math.abs(val);
        const deg = Math.floor(absVal);
        const min = (absVal - deg) * 60;
        
        // Format minutes as MM.MMMM
        const minWhole = Math.floor(min);
        const minFrac = min - minWhole;
        const minStr = minWhole.toString().padStart(2, '0') + '.' + 
                      (minFrac * 10000).toFixed(0).padStart(4, '0');
        
        // Format degrees: DD for latitude, DDD for longitude
        const degStr = deg.toString().padStart(isLongitude ? 3 : 2, '0');
        
        // Combine: DDMM.MMMM or DDDMM.MMMM
        return degStr + minStr;
    };

    const latStr = formatCoord(Math.abs(lat), false); // DDMM.MMMM
    const lngStr = formatCoord(Math.abs(lng), true);  // DDDMM.MMMM
    const latDir = lat >= 0 ? 'N' : 'S';
    const lngDir = lng >= 0 ? 'E' : 'W';

    return `*HQ,${TRACKER_ID},V1,123456,A,${latStr},${latDir},${lngStr},${lngDir},10.5,180,160126,FFFFFBFF#`;
}

const client = new net.Socket();

client.connect(PORT, HOST, () => {
    console.log(`Connected to bridge at ${HOST}:${PORT}`);

    // Simulate movement
    let lat = 7.865;
    let lng = 125.054;

    setInterval(() => {
        lat += 0.0001; // Move slightly
        lng += 0.0001;

        const data = createMessage(lat, lng);
        console.log('Sending:', data);
        client.write(data);
    }, 3000); // Send every 3 seconds
});

client.on('data', (data) => {
    console.log('Received from server:', data.toString());
});

client.on('close', () => {
    console.log('Connection closed');
});

client.on('error', (err) => {
    console.error('Connection error:', err.message);
});
