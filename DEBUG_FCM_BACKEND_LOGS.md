# Debug: Why No FCM Logs in Backend

## 🔍 Problem

You're not seeing any FCM-related logs in the backend console, which means either:
1. The Flutter app isn't successfully getting the FCM token (APNs issue)
2. The Flutter app isn't calling the backend endpoint
3. The request is failing before reaching the controller
4. The backend route isn't set up correctly

## ✅ Enhanced Logging Added

I've added comprehensive logging at every step:

### 1. **Flutter Side** (`fcm_notification_service.dart`)
- ✅ Detailed logs when sending token to backend
- ✅ Shows URL, user ID, token details, auth token presence
- ✅ Shows full request body and response

### 2. **Backend Auth Middleware** (`auth.js`)
- ✅ Logs when FCM token request reaches middleware
- ✅ Shows if authorization header is present
- ✅ Shows token verification success/failure

### 3. **Backend Controller** (`usersController.js`)
- ✅ Very detailed logs with separators for visibility
- ✅ Shows request method, URL, user ID, request body
- ✅ Shows validation steps
- ✅ Shows service call and response

### 4. **Backend Service** (`usersService.js`)
- ✅ Detailed database operation logs
- ✅ Shows SQL query execution
- ✅ Shows database result

## 📋 How to Debug

### Step 1: Check Flutter Logs

When you log in, you should see:

```
🔔 FCM: onUserLogin called
🍎 FCM: iOS - ensuring APNs token is available...
✅ FCM: APNs token available: <token>...
🔔 FCM: Requesting FCM token...
🔔 FCM: Token received: <token>...
═══════════════════════════════════════════════════════════
📤 FCM: SENDING TOKEN TO BACKEND
═══════════════════════════════════════════════════════════
   User ID: <user-id>
   Token (first 20 chars): <token>...
   Token length: <length>
   URL: http://192.168.1.4:3000/api/client/users/fcm-token
   Auth token present: Yes
   Making POST request...

📨 FCM: BACKEND RESPONSE RECEIVED
   Status code: 200
   Response body: {...}
```

**If you DON'T see "SENDING TOKEN TO BACKEND":**
- The FCM token wasn't retrieved (APNs issue)
- Check for APNs token errors

**If you see "SENDING TOKEN TO BACKEND" but no response:**
- Network issue
- Backend not running
- Wrong URL

### Step 2: Check Backend Logs

When the request reaches the backend, you should see:

```
🔐 AUTH MIDDLEWARE: FCM Token Request
   Path: /fcm-token
   Method: POST
   Authorization header: Present
✅ AUTH MIDDLEWARE: Token verified for user <user-id>

═══════════════════════════════════════════════════════════
📱 FCM TOKEN UPDATE REQUEST RECEIVED
═══════════════════════════════════════════════════════════
⏰ Timestamp: <timestamp>
🌐 Method: POST
📍 URL: /api/client/users/fcm-token
👤 Authenticated User ID: <user-id>
📦 Request Body: {"fcm_token":"<token>"}

📋 Processing FCM Token Update:
   User ID: <user-id>
   Token received: <token>...

💾 Calling usersService.updateFcmToken...

💾 DATABASE: Updating FCM token
   User ID: <user-id>
   Token: <token>...
   Executing SQL query...
✅ DATABASE: FCM token updated successfully
   Updated user: <email>
   Token saved: Yes

✅ FCM TOKEN UPDATE SUCCESSFUL
═══════════════════════════════════════════════════════════
```

**If you DON'T see "AUTH MIDDLEWARE: FCM Token Request":**
- Request never reached the backend
- Check Flutter logs for network errors
- Verify backend is running on `http://192.168.1.4:3000`
- Check if request is being sent to correct URL

**If you see "AUTH MIDDLEWARE" but not "FCM TOKEN UPDATE REQUEST":**
- Authentication failed
- Token expired or invalid
- Check Flutter logs for 401 response

**If you see "FCM TOKEN UPDATE REQUEST" but not "DATABASE":**
- Service call failed
- Check for error logs

## 🔧 Common Issues

### Issue 1: No Flutter Logs for "SENDING TOKEN TO BACKEND"

**Cause**: FCM token not retrieved (APNs issue)

**Solution**:
- Wait for APNs token to be ready
- Check iOS notification permissions
- Restart app and try again

### Issue 2: Flutter Shows "SENDING" but No Backend Logs

**Cause**: Request not reaching backend

**Solutions**:
- Verify backend is running: `cd BACKEND && npm run dev`
- Check backend URL in Flutter: `http://192.168.1.4:3000`
- Check network connectivity (phone and Mac on same WiFi)
- Check backend console for any startup errors

### Issue 3: Backend Shows Auth Error

**Cause**: Invalid or expired token

**Solutions**:
- Log out and log back in to get fresh token
- Check Flutter logs for 401 response
- Verify token is being sent in Authorization header

### Issue 4: Backend Shows Request but Database Not Updated

**Cause**: Database error

**Solutions**:
- Check database connection
- Check database logs
- Verify user exists in database
- Check for SQL errors in backend logs

## 🎯 Next Steps

1. **Restart backend** with enhanced logging:
   ```bash
   cd BACKEND
   npm run dev
   ```

2. **Restart Flutter app** completely

3. **Log in** and watch both consoles:
   - Flutter console (for "SENDING TOKEN TO BACKEND")
   - Backend console (for "FCM TOKEN UPDATE REQUEST")

4. **Share the logs** from both consoles so we can see exactly where it's failing!

The enhanced logging will show us exactly where the process is breaking! 🔍
