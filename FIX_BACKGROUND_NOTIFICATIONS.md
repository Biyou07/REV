# Fix: Notifications Not Showing When App is Closed

## 🔴 Problem

Notifications are being created in the database, but you're not receiving push notifications on your phone when the app is closed.

## ✅ Fixes Applied

### 1. **Improved FCM Message Payload** (`fcmService.js`)
- Added `contentAvailable: true` for iOS background notifications
- Added `mutableContent: true` for iOS notification extensions
- Added `apns-priority: 10` header for high-priority delivery
- Added `click_action` for Android background notifications
- Enhanced Android notification priority settings

### 2. **FCM Token Registration After Login** (`login_cubit.dart`)
- Added `FcmNotificationService().onUserLogin()` call after successful login
- Ensures FCM token is sent to backend immediately after login
- Handles errors gracefully (doesn't fail login if FCM fails)

### 3. **Enhanced Logging** (`fcmService.js`)
- Added detailed logging for FCM token lookup
- Added logging for message sending
- Better error messages when token is missing

## 🔍 Debugging Steps

### Step 1: Verify FCM Token is Saved

Check if your FCM token is in the database:

```sql
SELECT id, email, fcm_token 
FROM users 
WHERE id = '<your-user-id>';
```

**Expected**: `fcm_token` should have a long string value (starts with letters/numbers)

**If NULL**: The token wasn't saved. Check:
- Did you log in on the mobile app?
- Did the app request notification permissions?
- Check Flutter console for "✅ FCM: Token saved to backend"

### Step 2: Check Backend Logs

When a notification is sent, you should see:

```
📱 Sending notification to FCM token: <token>...
📤 Sending FCM message to token: <token>...
   Title: Rental Completed
   Body: Your rental for...
   Data: {"type":"rental_completed","related_entity_id":"..."}
✅ FCM notification sent successfully: <message-id>
```

**If you see**: `⚠️ No FCM token found for user <uuid>`
- User needs to log in on mobile app
- Token registration failed

### Step 3: Test FCM Token Registration

1. **Log out** from the app
2. **Log in** again
3. **Check Flutter console** for:
   ```
   ✅ FCM: Token updated after login
   ✅ FCM: Token saved to backend
   ```

### Step 4: Verify Notification Permissions

**On iOS:**
- Settings → REV → Notifications
- Should be enabled
- Check "Allow Notifications" is ON

**On Android:**
- Settings → Apps → REV → Notifications
- Should be enabled

## 🔧 Common Issues

### Issue 1: No FCM Token in Database

**Symptoms**: Backend logs show `⚠️ No FCM token found for user`

**Solution**:
1. Log out and log back in on mobile app
2. Check Flutter console for token registration
3. Verify notification permissions are granted

### Issue 2: Token Not Being Sent After Login

**Symptoms**: Token exists but wasn't sent after login

**Solution**: The fix I applied should handle this. After restarting the app:
1. Log out
2. Log back in
3. Token should be sent automatically

### Issue 3: iOS Notifications Not Working

**Symptoms**: Works on Android but not iOS

**Check**:
- APNs certificate configured in Firebase Console
- `GoogleService-Info.plist` is in the iOS project
- Notification permissions granted
- App is built with proper provisioning profile

### Issue 4: Android Notifications Not Working

**Symptoms**: Works on iOS but not Android

**Check**:
- `google-services.json` is in `android/app/`
- Notification channel is created
- App has notification permissions

## 📋 Testing Checklist

- [ ] FCM token is saved in database (check SQL)
- [ ] Backend logs show "FCM notification sent successfully"
- [ ] Notification permissions granted on device
- [ ] App logged in on mobile device
- [ ] Changed rental status to `reserved`, `rejected`, or `completed`
- [ ] Checked device notification tray
- [ ] Tried with app completely closed (not just backgrounded)

## 🎯 Next Steps

1. **Restart backend server** (to load updated FCM service)
2. **Restart mobile app** (to load updated login cubit)
3. **Log out and log back in** (to register FCM token)
4. **Change a rental status** to `reserved`, `rejected`, or `completed`
5. **Watch backend logs** for FCM sending confirmation
6. **Check your phone** for the notification

## 🔍 If Still Not Working

### Check Backend Logs

Look for these messages when changing rental status:

```
📱 Sending notification to FCM token: <token>...
✅ FCM notification sent successfully: <message-id>
```

**If you see errors**, share them and I can help debug.

### Verify Firebase Configuration

1. **Firebase Console** → Project Settings → Cloud Messaging
2. **Check APNs certificate** (iOS) or **Server key** (Android)
3. **Verify service account** JSON is in BACKEND folder

### Test Direct FCM Send

You can test FCM directly using Firebase Console:
1. Go to Firebase Console → Cloud Messaging
2. Send test message to your FCM token
3. If this works, the issue is in backend code
4. If this doesn't work, the issue is in Firebase/device setup

The fixes I applied should resolve the background notification issue! 🎉
