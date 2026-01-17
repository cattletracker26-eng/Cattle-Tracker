# 🔧 Fix Firestore Security Rules Error

## Problem
The error "Lookup failed: getAllTrackersStream" indicates that Firestore security rules are blocking access to the `trackers` collection.

## Solution: Update Firestore Security Rules

### Step 1: Go to Firebase Console
1. Visit: https://console.firebase.google.com
2. Select your project
3. Click on **Firestore Database** in the left menu
4. Click on the **Rules** tab

### Step 2: Update the Rules

Replace your current rules with this (or add the `trackers` collection rule):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated users to read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow authenticated users to read/write cattle
    match /cattle/{cattleId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    // Allow authenticated users to read/write trackers (for real-time tracking)
    match /trackers/{trackerId} {
      allow read: if request.auth != null;
      // Allow server (via service account) to write
      allow write: if true; // Or restrict to service account if needed
    }
    
    // Allow authenticated users to read their activity logs
    match /activity_logs/{logId} {
      allow read: if request.auth != null && 
                     resource.data.userId == request.auth.uid;
      allow write: if request.auth != null && 
                      request.resource.data.userId == request.auth.uid;
    }
    
    // Allow authenticated users to read/write geofence settings
    match /geofence_settings/{userId} {
      allow read, write: if request.auth != null && 
                            request.auth.uid == userId;
    }
  }
}
```

### Step 3: Publish the Rules
1. Click **Publish** button
2. Wait for confirmation

### Step 4: Test
1. Restart your Flutter app (hot restart or full restart)
2. The map should now load without errors

## Alternative: Temporary Open Rules (For Testing Only)

⚠️ **WARNING: Only use for testing! Not secure for production!**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

This allows any authenticated user to read/write any collection. Use only for testing!

## Verify Rules Are Applied

After updating rules:
1. Check the Rules tab shows your new rules
2. Restart Flutter app
3. Check if the error is gone
4. Verify trackers appear on the map

## Still Having Issues?

If the error persists:
1. Check you're logged in to the app
2. Verify Firebase is properly initialized
3. Check Flutter app logs for more details
4. Ensure `google-services.json` is up to date
