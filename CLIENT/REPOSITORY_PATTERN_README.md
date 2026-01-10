# Repository Pattern Refactoring - Signup Process

This refactoring implements the **Repository Pattern** for the signup process, replacing direct database access with API-based backend communication.

## Architecture Overview

```
UI Layer (Unchanged)
    ↓
SignupCubit (Updated - uses repository instead of factory)
    ↓
UserRepository Interface (New - abstraction)
    ↓
UserRepositoryImpl (New - backend API implementation)
    ↓
Backend API (Express.js server)
```

## Files Created/Modified

### 1. **UserRepository Interface** (`lib/data/repos/auth/user_repository.dart`)

- Defines the contract for user authentication operations
- Methods: `signup()`, `login()`, `emailExists()`, `getUserById()`, `updateUser()`
- Allows for easy testing and swapping implementations (API, local DB, mock)

### 2. **UserRepositoryImpl** (`lib/data/repos/auth/user_repository_impl.dart`)

- Implements the UserRepository interface
- Handles all HTTP communication with backend API
- Endpoints used:
  - `POST /api/client/users/register` - Create new user
  - `POST /api/client/users/login` - User login
  - `GET /api/client/users/email-exists?email=...` - Check email existence
  - `GET /api/client/users/:userId` - Get user profile
  - `PUT /api/client/users/:userId` - Update user profile
- Proper error handling with meaningful exception messages
- Configurable base URL (default: `http://localhost:3000/api/client`)

### 3. **SignupCubit** (`lib/Bloc/auth_state/sign_up_cubit.dart`)

- Updated import from old UserRepository to new interface
- `submit()` method now calls `_userRepository.signup()` with all fields:
  - firstName, lastName, email, password, phone (optional), licenseNumber (optional)
- Improved error handling - distinguishes email exists errors from network errors
- No changes to UI-facing methods (validators, update methods)

### 4. **SignupScreen** (`lib/ui/screens/auth/signup_screen.dart`)

- Updated to inject `UserRepositoryImpl` instead of old `UserRepository`
- No UI changes - form fields and styling remain identical

### 5. **pubspec.yaml**

- Added `http: ^1.1.0` dependency for API calls

## Data Flow

### Before (Old Factory Pattern):

```
SignupScreen → SignupCubit → UserRepository (Factory) → SQLite Database
```

### After (Repository Pattern):

```
SignupScreen → SignupCubit → UserRepository Interface → UserRepositoryImpl → Backend API
```

## Benefits

1. **Separation of Concerns**: UI and business logic don't know about HTTP/API details
2. **Testability**: Easy to mock UserRepository for unit tests
3. **Flexibility**: Can switch between API, local DB, or mock implementations
4. **Type Safety**: Interface ensures all implementations provide required methods
5. **Error Handling**: Centralized in repository layer with proper exceptions

## API Request/Response Examples

### Signup Request

```json
POST /api/client/users/register
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "john@example.com",
  "password": "securepass123",
  "phone": "0555123456",
  "license_number": "DL123456"
}
```

### Signup Response (Success)

```json
{
  "success": true,
  "userId": "uuid-string-here",
  "message": "User created successfully"
}
```

### Signup Response (Error - Email Exists)

```json
HTTP 409 Conflict
{
  "success": false,
  "message": "Email already exists"
}
```

## Backend Configuration

Update the base URL in your app to point to your backend:

```dart
// In signup_screen.dart or use dependency injection
SignUpCubit(UserRepositoryImpl(
  baseUrl: 'https://your-backend.com/api/client'
))
```

## Testing

### Mock Repository for Testing

```dart
class MockUserRepository implements UserRepository {
  @override
  Future<String> signup({...}) async {
    // Return test data
    return 'test-user-id';
  }
  // ... implement other methods
}

// In tests
testWidgets('signup success', (tester) async {
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => SignUpCubit(MockUserRepository()),
      child: SignupScreen(),
    )
  );
  // Test signup flow
});
```

## Next Steps

1. **Backend Implementation**: Ensure backend endpoints match expected format
2. **Environment Config**: Move base URL to environment variables
3. **Token Storage**: Add JWT token storage for authenticated requests
4. **Error Messages**: Localize error messages using app_localizations
5. **Loading States**: Add loading indicators during API calls
6. **Retry Logic**: Implement retry mechanism for network failures

## Notes

- Phone and license number are optional fields (can be null)
- All passwords are sent to backend for secure hashing (never hash on client)
- Session management uses `SessionService.setCurrentUserId()`
- UI and Cubit state management remain completely unchanged
- All validation logic remains in the Cubit layer
