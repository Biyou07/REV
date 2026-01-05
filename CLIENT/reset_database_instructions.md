# Database Reset Instructions

## Problem
The database exists but is missing the `rentals` and `favorits` tables because it was created before the schema was updated.

## Solution Options

### Option 1: Uninstall and Reinstall App (Recommended for development)
1. Completely uninstall the app from your device/simulator
2. Run the app again - it will create a fresh database with all tables

### Option 2: Programmatic Reset (Add temporary code)
Add this to your app to reset the database once:

```dart
// In main.dart or a debug screen, add this button temporarily:
ElevatedButton(
  onPressed: () async {
    await DBHelper().deleteDatabase();
    print('Database deleted - restart app');
    exit(0); // Force app to close
  },
  child: Text('Reset Database (Debug Only)'),
)
```

After running once and database is reset, remove this code.

### Option 3: Manual File Deletion
Delete the database file at:
`/Users/skout/Library/Containers/com.example.rev/Data/Documents/car_rental.db`

Then restart the app.
