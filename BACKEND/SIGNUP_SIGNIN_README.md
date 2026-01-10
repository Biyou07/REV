# Backend Signup/Signin Implementation

This backend implementation provides **signup and signin** functionality for the **client-side Car Rental app** using Express.js with PostgreSQL/Supabase.

## Architecture

```
Request → Route → Controller → Service → Repository → Database
         ↓         ↓            ↓          ↓           ↓
      Routing   HTTP Layer   Business   Data Layer   PostgreSQL
                            Logic +
                           Validation
```

## Files Overview

### 1. **server.js**

- Main entry point
- Sets up Express app, middleware, and routes
- Configures CORS, security headers, body parsing
- Starts server on configured port

### 2. **config/db.js**

- PostgreSQL connection pool
- Handles database connections efficiently
- Connection testing and error handling

### 3. **config/index.js**

- Centralized configuration
- Loads environment variables
- Exports config for use throughout app

### 4. **shared/models/user.js**

- User model/schema definition
- Methods to serialize user data
- Removes sensitive data (password) from responses

### 5. **client-app/services/usersService.js** (Repository)

- Database queries for users table
- CRUD operations (Create, Read, Update)
- Handles PostgreSQL errors (duplicate emails, etc.)

### 6. **client-app/services/authService.js** (Service)

- **Business logic layer**
- **Validation that mirrors Flutter frontend exactly**
- Password hashing (bcrypt)
- JWT token generation and verification
- Signup and signin logic

### 7. **client-app/controllers/usersController.js**

- HTTP request/response handling
- Calls service methods
- Sends JSON responses

### 8. **client-app/routes/users.js**

- Route definitions
- Maps HTTP methods to controller functions
- Protected vs public routes

### 9. **client-app/middlewares/auth.js**

- JWT authentication middleware
- Verifies tokens on protected routes

### 10. **client-app/middlewares/errorHandler.js**

- Centralized error handling
- Consistent error response format

## Validation Rules (Mirrors Flutter)

All validation rules **exactly match** the Flutter frontend:

### First Name

```javascript
- Required
- Minimum 2 characters
- Only letters (a-zA-Z)
```

### Last Name

```javascript
- Required
- Minimum 2 characters
- Only letters (a-zA-Z)
```

### Email

```javascript
- Required
- Valid email format (contains @ and .)
- Must be unique in database
```

### Password

```javascript
- Required
- Minimum 6 characters
```

### Phone (Optional)

```javascript
- Optional field
- If provided: exactly 10 digits (Algerian standard)
```

### License Number (Optional)

```javascript
- Optional field
- If provided: minimum 5 characters
```

## API Endpoints

### POST /api/client/users/register

**Signup - Create new customer account**

Request Body:

```json
{
  "first_name": "John",
  "last_name": "Doe",
  "email": "john@example.com",
  "password": "securepass123",
  "phone": "0555123456",
  "license_number": "DL123456"
}
```

Success Response (201):

```json
{
  "success": true,
  "message": "User created successfully",
  "userId": 1,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "first_name": "John",
    "last_name": "Doe",
    "email": "john@example.com",
    "phone": "0555123456",
    "license_number": "DL123456",
    "role": "customer",
    "created_at": "2026-01-05T..."
  }
}
```

Validation Error Response (400):

```json
{
  "success": false,
  "message": "Validation failed",
  "errors": {
    "first_name": "Only letters allowed",
    "email": "Enter a valid email"
  }
}
```

Duplicate Email Response (409):

```json
{
  "success": false,
  "message": "Email already exists"
}
```

### POST /api/client/users/login

**Signin - Authenticate existing user**

Request Body:

```json
{
  "email": "john@example.com",
  "password": "securepass123"
}
```

Success Response (200):

```json
{
  "success": true,
  "message": "Login successful",
  "userId": 1,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "first_name": "John",
    "last_name": "Doe",
    "email": "john@example.com",
    "role": "customer"
  }
}
```

Invalid Credentials Response (401):

```json
{
  "success": false,
  "message": "Invalid email or password"
}
```

### GET /api/client/users/email-exists?email=user@example.com

**Check if email exists (for frontend validation)**

Success Response (200):

```json
{
  "exists": true
}
```

### GET /api/client/users/:id

**Get user profile (protected route)**

Headers:

```
Authorization: Bearer <jwt_token>
```

Success Response (200):

```json
{
  "id": 1,
  "first_name": "John",
  "last_name": "Doe",
  "email": "john@example.com",
  "phone": "0555123456",
  "role": "customer"
}
```

## Security Features

1. **Password Hashing**: Bcrypt with salt rounds 10
2. **JWT Tokens**: Secure authentication with 7-day expiration
3. **No Password in Responses**: Password hash never returned
4. **Role Enforcement**: Role is always 'customer' on signup
5. **Input Validation**: All inputs validated before processing
6. **SQL Injection Protection**: Parameterized queries
7. **Security Headers**: Helmet middleware

## Setup & Running

1. **Install dependencies**:

```bash
cd /Users/skout/project_mobile/REV/BACKEND
npm install
```

2. **Configure environment**:

```bash
cp .env.example .env
# Edit .env with your database credentials
```

3. **Run migrations** (create users table):

```sql
-- Run the schema SQL provided in your database
```

4. **Start server**:

```bash
npm run dev  # Development with nodemon
npm start    # Production
```

5. **Test endpoints**:

```bash
# Signup
curl -X POST http://localhost:3000/api/client/users/register \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "John",
    "last_name": "Doe",
    "email": "john@example.com",
    "password": "pass123",
    "phone": "0555123456"
  }'

# Signin
curl -X POST http://localhost:3000/api/client/users/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "password": "pass123"
  }'
```

## Integration with Flutter

Update your Flutter UserRepositoryImpl base URL:

```dart
UserRepositoryImpl({
  this.baseUrl = 'http://your-server-ip:3000/api/client'
})
```

The backend now matches your Flutter validation exactly, so all frontend validations will align with backend validations.

## Error Handling

All errors follow consistent format:

```json
{
  "success": false,
  "message": "Error description",
  "errors": {} // Optional validation errors
}
```

HTTP Status Codes:

- `200`: Success (signin, get user)
- `201`: Created (signup)
- `400`: Bad Request (validation errors)
- `401`: Unauthorized (invalid credentials/token)
- `404`: Not Found (user not found)
- `409`: Conflict (duplicate email)
- `500`: Internal Server Error

## Next Steps

1. Add email verification
2. Add password reset functionality
3. Add refresh tokens
4. Add rate limiting
5. Add logging system
6. Add unit tests
7. Deploy to production
