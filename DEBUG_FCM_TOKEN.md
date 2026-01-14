# Debug: FCM Token Not Being Saved

## 🔴 Problem

FCM token is `NULL` in the database, meaning the token isn't being registered when you log in.

## ✅ Enhanced Logging Added

I've added comprehensive logging throughout the FCM token registration flow to help identify where it's failing.

## 🔍 Debugging Steps

### Step 1: Restart Everything

1. **Restart backend server**:
   ```bash
   cd BACKEND
   # Stop server (Ctrl+C)
   npm run dev
   ```

2. **Restart mobile app**:
   - Close app completely
   - Rebuild/restart from Xcode or Flutter

### Step 2: Log Out and Log Back In

1. **Log out** from the app
2. **Log back in** with your credentials
3. **Watch both consoles** (Flutter and Backend)

### Step 3: Check Flutter Console

Look for these logs in Flutter console:

```
🔔 FCM: onUserLogin called
🔔 FCM: Requesting FCM token...
🔔 FCM: Token received: <token>...
🔔 FCM: Full token length: <number>
🔔 FCM: User is logged in, sending token to backend...
📤 FCM: Sending token to backend...
   User ID: <uuid>
   Token (first 20 chars): <token>...
   URL: http://192.168.1.4:3000/api/client/users/fcm-token
📨 FCM: Backend response status: 200
✅ FCM: Token saved to backend successfully!
```

**If you see errors**, note them down.

### Step 4: Check Backend Console

Look for these logs in backend console:

```
📱 FCM Token Update Request:
   User ID: <uuid>
   Token received: <token>... (length: <number>)
💾 Updating FCM token in database:
   User ID: <uuid>
   Token: <token>... (length: <number>)
✅ FCM token updated in database
   Updated user: <email>
   Token saved: Yes
✅ FCM token updated successfully for user <uuid>
```

**If you see errors**, note them down.

### Step 5: Verify in Database

After logging in, check the database:

```sql
SELECT id, email, fcm_token 
FROM users 
WHERE id = '<your-user-id>';
```

**Expected**: `fcm_token` should have a long string value.

## 🔧 Common Issues & Solutions

### Issue 1: "FCM: FirebaseMessaging not initialized"

**Symptoms**: Flutter console shows `⚠️ FCM: FirebaseMessaging not initialized`

**Solution**:
- Check if Firebase is initialized in `main.dart`
- Verify you're on iOS/Android (not macOS)
- Check for Firebase initialization errors

### Issue 2: "No token available"

**Symptoms**: Flutter console shows `⚠️ FCM: No token available`

**Solution**:
- Check notification permissions are granted
- On iOS: Settings → REV → Notifications → Enable
- On Android: Settings → Apps → REV → Notifications → Enable
- Try uninstalling and reinstalling the app

### Issue 3: "No user logged in, skipping token save"

**Symptoms**: Flutter console shows `⚠️ FCM: No user logged in`

**Solution**:
- This happens if token is retrieved before login completes
- The `onUserLogin()` call should fix this
- Make sure you're calling it AFTER `SessionService.setCurrentUserId()`

### Issue 4: "Failed to save token - 401"

**Symptoms**: Flutter console shows `❌ FCM: Failed to save token - 401`

**Solution**:
- Authentication token is invalid or expired
- Try logging out and logging back in
- Check if `SessionService.getToken()` returns a valid token

### Issue 5: "Failed to save token - 400"

**Symptoms**: Backend shows `❌ FCM token is missing in request body`

**Solution**:
- Token isn't being sent in request body
- Check Flutter logs to see if token was retrieved
- Verify the API endpoint URL is correct

### Issue 6: "User not found"

**Symptoms**: Backend shows `❌ User not found in database`

**Solution**:
- User ID from token doesn't match database
- Check if user exists in database
- Verify UUID format is correct

## 📋 Expected Flow

1. **User logs in** → `LoginCubit.submit()` succeeds
2. **Session saved** → `SessionService.setCurrentUserId(userId)`
3. **FCM token requested** → `FcmNotificationService().onUserLogin()`
4. **Token retrieved** → `_firebaseMessaging.getToken()`
5. **Token sent to backend** → `_sendTokenToBackend(token)`
6. **Backend receives** → `POST /api/client/users/fcm-token`
7. **Database updated** → `UPDATE users SET fcm_token = ...`
8. **Success!** → Token saved in database

## 🧪 Manual Test

You can manually test the token registration:

1. **Get your FCM token** from Flutter console (look for `Token received:`)
2. **Manually update database**:
   ```sql
   UPDATE users 
   SET fcm_token = '<your-fcm-token-here>'
   WHERE id = '<your-user-id>';
   ```
3. **Test notification** by changing a rental status
4. **If notification works**, the issue is in token registration
5. **If notification doesn't work**, the issue is in FCM setup

## 🎯 Next Steps

1. **Restart backend and app**
2. **Log out and log back in**
3. **Watch both consoles** for the logs above
4. **Share the logs** if you see any errors
5. **Check database** to verify token was saved

The enhanced logging will show exactly where the token registration is failing! 🔍
