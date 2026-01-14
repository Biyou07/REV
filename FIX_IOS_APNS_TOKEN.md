# Fix: iOS APNs Token Not Set Error

## 🔴 Error

```
[firebase_messaging/apns-token-not-set] APNS token has not been set yet. 
Please ensure the APNs token is available by calling `getAPNSToken()`.
```

## ✅ Solution Applied

### Problem
On iOS, FCM requires the APNs (Apple Push Notification Service) token to be set before you can get the FCM token. The APNs token is registered asynchronously when the app calls `registerForRemoteNotifications()`.

### Fixes

1. **Added APNs token check in `_getFcmToken()`**:
   - Checks for APNs token before requesting FCM token
   - Waits and retries if APNs token isn't ready
   - Handles the error gracefully

2. **Added APNs token check in `onUserLogin()`**:
   - Ensures APNs token is available before getting FCM token
   - Schedules automatic retry if APNs isn't ready yet

3. **Enhanced AppDelegate logging**:
   - Logs when APNs token is received
   - Logs when token is set in FCM

## 🔍 How It Works

### iOS Notification Flow:
1. **App starts** → `registerForRemoteNotifications()` called
2. **iOS requests APNs token** → Asynchronous process
3. **APNs token received** → `didRegisterForRemoteNotificationsWithDeviceToken` called
4. **APNs token set in FCM** → `Messaging.messaging().apnsToken = deviceToken`
5. **FCM token can be retrieved** → `getToken()` works now

### The Fix:
- **Before**: Tried to get FCM token immediately → Failed if APNs not ready
- **After**: Checks APNs token first → Waits/retries if not ready → Gets FCM token when ready

## 📋 Testing

### Step 1: Restart App
```bash
# Close app completely
# Rebuild from Xcode or Flutter
```

### Step 2: Watch Logs

**On app start**, you should see:
```
📱 AppDelegate: Registered for remote notifications
📱 AppDelegate: Set FCM messaging delegate
📱 AppDelegate: APNs token received, setting in FCM
✅ AppDelegate: APNs token set in FCM messaging
```

**On login/signup**, you should see:
```
🔔 FCM: onUserLogin called
🍎 FCM: iOS - ensuring APNs token is available...
✅ FCM: APNs token available: <token>...
🔔 FCM: Requesting FCM token...
🔔 FCM: Token received: <token>...
✅ FCM: Token saved to backend successfully!
```

### Step 3: If APNs Not Ready

If you see:
```
⚠️ FCM: APNs token not ready yet, will retry in background
```

The app will automatically retry after 3 seconds. You should see:
```
🔄 FCM: Retrying token retrieval after APNs registration...
✅ FCM: APNs token available after retry
🔔 FCM: Token received: <token>...
```

## 🔧 Common Issues

### Issue 1: APNs Token Never Received

**Symptoms**: Always shows "APNs token not available"

**Solutions**:
- Check notification permissions are granted
- Verify `GoogleService-Info.plist` is in project
- Check Xcode project settings for Push Notifications capability
- Ensure app is built with proper provisioning profile

### Issue 2: Retry Not Working

**Symptoms**: Token never gets retrieved even after retry

**Solutions**:
- Check if app has notification permissions
- Verify Firebase is properly configured
- Check Xcode console for APNs errors
- Try uninstalling and reinstalling the app

### Issue 3: Token Retrieved But Not Saved

**Symptoms**: Token retrieved but database still NULL

**Solutions**:
- Check backend logs for token update request
- Verify authentication token is valid
- Check network connectivity
- Verify backend endpoint is working

## ✅ Expected Result

After the fix:
- ✅ APNs token is checked before FCM token request
- ✅ Automatic retry if APNs not ready
- ✅ FCM token retrieved successfully
- ✅ Token saved to database
- ✅ Notifications work when app is closed

## 🎯 Next Steps

1. **Restart app** completely
2. **Log in or sign up**
3. **Watch Flutter console** for APNs/FCM logs
4. **Check backend console** for token update
5. **Verify database** has `fcm_token` value

The fix should resolve the APNs token error! 🎉
