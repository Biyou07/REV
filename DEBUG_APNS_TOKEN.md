# Debug: APNs Token Not Available

## 🔴 Problem

The APNs token is not becoming available, which prevents the FCM token from being retrieved. This results in:
- FCM token remains `null` in the database
- No backend logs for FCM token updates
- Notifications not working when app is closed

## 🔍 Root Cause

On iOS, the APNs (Apple Push Notification Service) token registration happens **asynchronously**:
1. App calls `registerForRemoteNotifications()`
2. iOS requests token from Apple servers (can take several seconds)
3. Token arrives in `didRegisterForRemoteNotificationsWithDeviceToken` callback
4. Token is set in FCM: `Messaging.messaging().apnsToken = deviceToken`
5. **Only then** can FCM token be retrieved

The issue is that we're checking for the APNs token too early, before iOS has finished registering.

## ✅ Solution Applied

### 1. Added APNs Token Listener
- Polls for APNs token every 2 seconds
- Maximum 15 attempts (30 seconds total)
- Automatically fetches FCM token when APNs becomes available
- Runs in background without blocking

### 2. Enhanced Logging
- Backend now logs all FCM token requests
- Auth middleware logs token verification
- Flutter logs show APNs polling status

### 3. Non-Blocking Retry
- `onUserLogin()` no longer blocks waiting for APNs
- APNs listener handles token retrieval automatically
- Multiple retry mechanisms ensure token is eventually retrieved

## 📋 Testing Steps

### Step 1: Check Xcode Console
When app launches, you should see:
```
📱 AppDelegate: Registered for remote notifications
📱 AppDelegate: Set FCM messaging delegate
📱 AppDelegate: APNs token received, setting in FCM
✅ AppDelegate: APNs token set in FCM messaging
```

**If you DON'T see "APNs token received":**
- Check notification permissions in iOS Settings
- Verify `GoogleService-Info.plist` is in project
- Check Xcode project has Push Notifications capability enabled
- Verify app is signed with proper provisioning profile

### Step 2: Check Flutter Console
After login, you should see:
```
🔔 FCM: onUserLogin called
🍎 FCM: iOS - checking APNs token...
🔄 FCM: Waiting for APNs token... (attempt 1/15)
🔄 FCM: Waiting for APNs token... (attempt 2/15)
...
✅ FCM: APNs token became available!
🔔 FCM: APNs ready, fetching FCM token...
🔔 FCM: Token received: <token>...
📤 FCM: SENDING TOKEN TO BACKEND
```

### Step 3: Check Backend Console
You should see:
```
🔐 AUTH MIDDLEWARE: FCM token request received
✅ AUTH MIDDLEWARE: Token verified for user <id>
═══════════════════════════════════════════════════════════
📱 FCM TOKEN UPDATE REQUEST RECEIVED
═══════════════════════════════════════════════════════════
💾 DATABASE: Updating FCM token
✅ DATABASE: FCM token updated successfully
```

## 🛠️ Troubleshooting

### Issue 1: APNs Token Never Arrives

**Symptoms**: Listener keeps polling but token never becomes available

**Solutions**:
1. **Check Notification Permissions**:
   - Go to iOS Settings > REV > Notifications
   - Ensure "Allow Notifications" is ON

2. **Check Xcode Console**:
   - Look for "APNs token received" message
   - If missing, check for errors in Xcode console

3. **Verify Firebase Configuration**:
   - Ensure `GoogleService-Info.plist` is in project
   - Check it's added to Xcode target

4. **Check Push Notifications Capability**:
   - In Xcode: Target > Signing & Capabilities
   - Ensure "Push Notifications" capability is added

5. **Verify Provisioning Profile**:
   - Ensure profile includes Push Notifications entitlement
   - Re-download and install profile if needed

### Issue 2: APNs Token Arrives But FCM Token Still Fails

**Symptoms**: See "APNs token received" but FCM token retrieval fails

**Solutions**:
1. Check Firebase project configuration
2. Verify `GoogleService-Info.plist` matches Firebase project
3. Check network connectivity
4. Look for Firebase errors in Xcode console

### Issue 3: Backend Not Receiving Request

**Symptoms**: Flutter logs show token sent, but backend shows nothing

**Solutions**:
1. **Check Network**:
   - Verify phone and Mac are on same WiFi
   - Check backend is running on `192.168.1.4:3000`
   - Test with: `curl http://192.168.1.4:3000/health`

2. **Check Auth Token**:
   - Verify Flutter logs show "Auth token present: Yes"
   - Check token is not expired
   - Verify token format in logs

3. **Check Backend Logs**:
   - Look for any errors before request reaches controller
   - Check if request is being blocked by middleware
   - Verify route is registered correctly

## ✅ Expected Result

After fix:
- ✅ APNs token listener polls and detects token
- ✅ FCM token retrieved automatically when APNs ready
- ✅ Token sent to backend with detailed logs
- ✅ Backend receives and saves token
- ✅ Database shows `fcm_token` value
- ✅ Notifications work when app is closed

## 🎯 Next Steps

1. **Restart app completely** (close from app switcher)
2. **Grant notification permissions** if prompted
3. **Log in** and watch Flutter console
4. **Wait up to 30 seconds** for APNs token (listener will poll)
5. **Check backend console** for token update logs
6. **Verify database**: `SELECT fcm_token FROM users WHERE id = '<your-id>';`

The APNs listener should automatically handle token retrieval! 🎉
