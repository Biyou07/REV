# Troubleshooting: APNs Token Not Available

## 🔴 Problem

APNs token is not becoming available after 30+ seconds of polling. This prevents FCM token retrieval.

## 🔍 Diagnostic Steps

### Step 1: Check Xcode Console

**Open Xcode and run the app from Xcode (not Flutter CLI)**. Watch the Xcode console for:

#### ✅ Expected Logs (Success):
```
📱 AppDelegate: Requesting notification authorization...
✅ AppDelegate: Authorization granted: true
📱 AppDelegate: Registered for remote notifications (initial attempt)
📱 AppDelegate: APNs token received, setting in FCM
✅ AppDelegate: APNs token set in FCM messaging
```

#### ❌ Error Logs (Failure):
```
❌ AppDelegate: Authorization error: <error>
⚠️ AppDelegate: User denied notification permissions
❌ AppDelegate: Failed to register for remote notifications
   Error code: 3010
   ⚠️ Push notifications not enabled in provisioning profile
```

### Step 2: Check Notification Permissions

1. **On iPhone**: Settings > REV > Notifications
2. **Verify**: "Allow Notifications" is ON
3. **If OFF**: Turn it ON and restart the app

### Step 3: Check Xcode Project Settings

1. **Open Xcode**: `CLIENT/ios/Runner.xcworkspace`
2. **Select Target**: Runner
3. **Go to**: Signing & Capabilities tab
4. **Verify**: "Push Notifications" capability is added
5. **If missing**: Click "+ Capability" and add "Push Notifications"

### Step 4: Check Provisioning Profile

1. **In Xcode**: Target > Signing & Capabilities
2. **Check**: "Automatically manage signing" is checked
3. **Or manually**: Verify your provisioning profile includes Push Notifications entitlement
4. **Download**: Re-download provisioning profile if needed

### Step 5: Verify Firebase Configuration

1. **Check file exists**: `CLIENT/ios/Runner/GoogleService-Info.plist`
2. **Verify in Xcode**: File is added to target (check Target Membership)
3. **Check content**: File should have valid Firebase project configuration

### Step 6: Check AppDelegate

The AppDelegate should:
- Request notification authorization
- Register for remote notifications
- Handle `didRegisterForRemoteNotificationsWithDeviceToken` callback
- Set APNs token in FCM: `Messaging.messaging().apnsToken = deviceToken`

## 🛠️ Common Issues & Fixes

### Issue 1: Error Code 3010 - No Valid 'aps-environment' Entitlement

**Symptoms**: Xcode console shows error code 3010

**Fix**:
1. Open Xcode project
2. Select Runner target
3. Go to Signing & Capabilities
4. Add "Push Notifications" capability
5. Clean build folder (Cmd+Shift+K)
6. Rebuild and run

### Issue 2: User Denied Permissions

**Symptoms**: Xcode shows "Authorization granted: false"

**Fix**:
1. Go to iOS Settings > REV > Notifications
2. Turn ON "Allow Notifications"
3. Uninstall and reinstall the app
4. Grant permissions when prompted

### Issue 3: Provisioning Profile Missing Push Entitlement

**Symptoms**: Error code 3010 or no APNs token received

**Fix**:
1. In Xcode: Target > Signing & Capabilities
2. Ensure "Automatically manage signing" is ON
3. Select correct Team
4. Xcode will regenerate provisioning profile with Push Notifications
5. If manual: Download new profile from Apple Developer Portal

### Issue 4: GoogleService-Info.plist Not in Target

**Symptoms**: Firebase errors or APNs not working

**Fix**:
1. In Xcode: Select `GoogleService-Info.plist`
2. Check Target Membership: Runner should be checked
3. If not: Check the box for Runner target

### Issue 5: AppDelegate Not Called

**Symptoms**: No AppDelegate logs in Xcode console

**Fix**:
1. Ensure `AppDelegate.swift` is in project
2. Check it's added to Runner target
3. Verify `@main` attribute is present
4. Clean build folder and rebuild

## ✅ Verification Checklist

After applying fixes, verify:

- [ ] Xcode console shows "APNs token received"
- [ ] Flutter console shows "APNs token became available"
- [ ] FCM token is retrieved successfully
- [ ] Token is sent to backend (check backend logs)
- [ ] Database has `fcm_token` value

## 🎯 Next Steps

1. **Run from Xcode** (not Flutter CLI) to see native logs
2. **Check Xcode console** for AppDelegate messages
3. **Follow diagnostic steps** above
4. **Apply fixes** based on error messages
5. **Restart app** and verify APNs token is received

## 📝 Important Notes

- **APNs token registration is asynchronous** - can take 5-30 seconds
- **Must run from Xcode** to see native iOS logs
- **Physical device required** - APNs doesn't work on simulator
- **Provisioning profile must have Push Notifications** enabled
- **Notification permissions must be granted** by user

If APNs token still doesn't arrive after all checks, the issue is likely:
- Missing Push Notifications capability in Xcode
- Provisioning profile without Push entitlement
- User denied notification permissions
