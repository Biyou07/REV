# Network Setup for iPhone Connection

## Configuration Summary

The CLIENT app has been configured to connect to the backend running on your Mac at IP address `192.168.1.4:3000`.

## Updated Files

1. **`CLIENT/lib/main.dart`**
   - Changed `baseUrl` from `http://localhost:3000` to `http://192.168.1.4:3000`

2. **`CLIENT/lib/data/services/fcm_notification_service.dart`**
   - Updated `baseUrl` to `http://192.168.1.4:3000`

3. **`CLIENT/lib/ui/screens/notifications/notifications_screen.dart`**
   - Updated hardcoded URL to `http://192.168.1.4:3000`

4. **`CLIENT/lib/ui/screens/rentals/screens/rental_details_screen.dart`**
   - Updated both instances to `http://192.168.1.4:3000`

## Backend Server Configuration

Make sure your backend server is configured to listen on all network interfaces (not just localhost):

### Option 1: Check server.js
The server should listen on `0.0.0.0` or your Mac's IP:

```javascript
app.listen(3000, '0.0.0.0', () => {
  console.log(`Server running on http://0.0.0.0:3000`);
});
```

### Option 2: Environment Variable
Set `HOST=0.0.0.0` in your `.env` file or when starting the server.

## Testing Connection

1. **Start Backend Server**:
   ```bash
   cd BACKEND
   node server.js
   # or
   npm start
   ```

2. **Verify Backend is Accessible**:
   - On your Mac, open browser: `http://192.168.1.4:3000`
   - Should see your API response or welcome message

3. **Run CLIENT App on iPhone**:
   ```bash
   cd CLIENT
   flutter run -d "your-iphone-name"
   ```

4. **Check Logs**:
   - Backend should show incoming requests from `192.168.1.4` or your iPhone's IP
   - CLIENT app logs should show successful API calls

## Troubleshooting

### If iPhone Can't Connect:

1. **Check Mac Firewall**:
   - System Settings → Network → Firewall
   - Make sure port 3000 is allowed, or temporarily disable firewall for testing

2. **Verify Mac IP Address**:
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```
   - If IP changed, update all URLs in CLIENT app

3. **Check Backend is Listening on All Interfaces**:
   ```bash
   netstat -an | grep 3000
   ```
   - Should see `0.0.0.0:3000` or `192.168.1.4:3000`, not just `127.0.0.1:3000`

4. **Test from iPhone Browser**:
   - Open Safari on iPhone
   - Navigate to: `http://192.168.1.4:3000`
   - If this works, the network is fine and it's an app configuration issue

5. **Check Same WiFi Network**:
   - Both Mac and iPhone must be on the same WiFi network
   - Verify WiFi network name matches

## Switching Between Simulator and Physical Device

If you want to easily switch between iOS Simulator (localhost) and physical iPhone (Mac IP):

### Option 1: Use Platform Detection
```dart
import 'dart:io';

String getBaseUrl() {
  if (Platform.isIOS) {
    // Check if running on simulator
    // Simulator uses localhost, physical device uses Mac IP
    return 'http://192.168.1.4:3000'; // For physical device
  }
  return 'http://localhost:3000'; // For simulator
}
```

### Option 2: Use Environment Variable
Create a `.env` file or use Flutter's environment variables.

### Option 3: Comment/Uncomment
Simply comment/uncomment the baseUrl line in `main.dart`:
```dart
// For iOS Simulator:
// const baseUrl = 'http://localhost:3000';

// For physical iPhone:
const baseUrl = 'http://192.168.1.4:3000';
```

## Current Configuration

- **Mac IP**: `192.168.1.4`
- **Backend Port**: `3000`
- **Backend URL**: `http://192.168.1.4:3000`

If your Mac's IP address changes (e.g., after reconnecting to WiFi), update all instances of `192.168.1.4` in the CLIENT app.
