# Debug: Notifications Not Being Created

## 🔴 Problem

Notifications are not being created in the database when rental status changes.

## 🔍 Debugging Steps Added

I've added comprehensive logging to track the notification flow:

### 1. **Status Update Logging** (`rentalsService.js`)
- Logs when status change occurs
- Logs which status was changed to
- Logs if notification is needed for that status
- Logs notification result

### 2. **Notification Service Logging** (`fcmService.js`)
- Logs when saving notification to database
- Logs notification details (title, type, related entity)
- Logs database save result
- Logs FCM send attempt and result

### 3. **Database Logging** (`notificationsService.js`)
- Logs all parameters before database insert
- Logs successful creation with notification ID
- Logs database errors with details

## 📋 How to Debug

### Step 1: Check Backend Logs

When you change a rental status, watch the backend console for:

```
🔔 Checking if notification needed for status: <status>
```

**If you see:**
- `ℹ️ No notification configured for status: <status>` → That status doesn't trigger notifications
- `📤 Sending... notification` → Notification is being attempted
- `💾 Saving notification to database` → Database save is being attempted
- `✅ Notification saved to database with ID: <id>` → Success!
- `❌ Error...` → Check the error message

### Step 2: Check Which Statuses Trigger Notifications

**Currently, notifications are only sent for:**
- ✅ `reserved` (approved) → "Rental Approved! 🎉"
- ✅ `rejected` → "Rental Request Rejected"
- ✅ `completed` → "Rental Completed"

**Statuses that DON'T trigger notifications:**
- ❌ `pending_approval`
- ❌ `rented`
- ❌ `active`
- ❌ `cancelled`
- ❌ `overdue`

### Step 3: Test with Supported Status

Try changing a rental status to one of these:
1. **`reserved`** (approved) - Should create notification
2. **`rejected`** - Should create notification
3. **`completed`** - Should create notification

### Step 4: Check Database Directly

```sql
-- Check if notifications table exists
SELECT * FROM notifications ORDER BY created_at DESC LIMIT 10;

-- Check for notifications for a specific user
SELECT * FROM notifications WHERE user_id = '<user-uuid>' ORDER BY created_at DESC;
```

## 🔧 Common Issues

### Issue 1: Wrong Status
**Problem**: Changing to `rented` or `active` won't create notifications.

**Solution**: Change to `reserved`, `rejected`, or `completed` to test.

### Issue 2: Database Error
**Problem**: Check logs for database errors.

**Solution**: Look for `❌ Database error creating notification` in logs.

### Issue 3: Firebase Not Initialized
**Problem**: FCM service might not be initialized.

**Solution**: Check for `⚠️ Firebase Admin SDK not initialized` in logs.

### Issue 4: User Has No FCM Token
**Problem**: User hasn't logged in on mobile app to register FCM token.

**Solution**: 
- User must log in on mobile app
- App must request notification permissions
- FCM token must be sent to backend

## 🧪 Test Notification Flow

### Manual Test Script

You can test the notification creation directly:

```javascript
// In backend console or test script
const fcmService = require('./shared/services/fcmService');

await fcmService.sendAndSaveNotification(
  'user-uuid-here',
  {
    title: "Test Notification",
    body: "This is a test notification",
    type: "test",
    relatedEntityId: "rental-uuid-here"
  }
);
```

## 📊 Expected Log Output

When a notification is successfully created, you should see:

```
🔔 Checking if notification needed for status: reserved
📤 Sending approval notification to user <uuid>
💾 Saving notification to database for user <uuid>
   Title: Rental Approved! 🎉
   Type: rental_approved
   Related Entity ID: <rental-uuid>
📝 Creating notification in database:
   User ID: <uuid>
   Title: Rental Approved! 🎉
   Message: Your rental request for <brand> <model> has been approved.
   Type: rental_approved
   Related Entity ID: <rental-uuid>
✅ Notification created successfully with ID: <notification-id>
✅ Notification saved to database with ID: <notification-id>
📱 Attempting to send FCM notification...
✅ FCM notification sent successfully
✅ Notification result: true
```

## 🎯 Next Steps

1. **Change a rental status** to `reserved`, `rejected`, or `completed`
2. **Watch the backend console** for the log messages above
3. **Check the database** to see if notification was created
4. **Share the logs** if you see any errors

The added logging will help us identify exactly where the notification flow is failing!
