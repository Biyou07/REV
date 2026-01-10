# Favorites and Rentals Backend Integration

## Overview

This document describes the implementation of favorites and rentals features with full backend integration following the repository pattern architecture.

## Architecture

### Backend Structure (Express.js + Supabase PostgreSQL)

```
Route → Controller → Service → Database
```

### Flutter Structure

```
UI → Cubit → Repository Interface → API Repository Implementation → HTTP Client → Backend
```

## Backend Implementation

### 1. Database Schema (`database_schema.sql`)

#### Favorites Table

```sql
CREATE TABLE IF NOT EXISTS favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  car_id INTEGER NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, car_id)
);
```

#### Rentals Table

```sql
CREATE TABLE IF NOT EXISTS rentals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  car_id INTEGER NOT NULL,
  start_date TIMESTAMP NOT NULL,
  end_date TIMESTAMP NOT NULL,
  total_price DECIMAL(10, 2) NOT NULL,
  status VARCHAR(20) DEFAULT 'active',
  pickup_location VARCHAR(255),
  dropoff_location VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 2. Services (Repository Layer)

#### `favoritesService.js`

- `addFavorite(userId, carId)` - Add favorite with conflict handling
- `removeFavorite(userId, carId)` - Remove favorite
- `getFavorites(userId)` - Get all favorites with car details
- `isFavorite(userId, carId)` - Check if car is favorited
- `getFavoritesCount(userId)` - Get count of favorites
- `clearFavorites(userId)` - Remove all favorites

#### `rentalsService.js`

- `createRental(data)` - Create new rental
- `getRentalsByUserId(userId)` - Get user's rentals with car details
- `getRentalById(rentalId)` - Get single rental
- `updateRentalStatus(rentalId, status)` - Update rental status
- `getActiveRentals(userId)` - Get only active rentals
- `getRentalsCount(userId)` - Get count of rentals
- `deleteRental(rentalId)` - Delete rental

### 3. Controllers (HTTP Handlers)

#### `favoritesController.js`

- `POST /favorites` - Add favorite
- `DELETE /favorites/:carId` - Remove favorite
- `GET /favorites` - Get all favorites
- `GET /favorites/check/:carId` - Check if favorite

#### `rentalsController.js`

- `POST /rentals` - Create rental
- `GET /rentals` - Get all rentals
- `GET /rentals/active` - Get active rentals
- `GET /rentals/:id` - Get rental by ID
- `PUT /rentals/:id/status` - Update rental status

### 4. Routes

#### `routes/favorites.js`

All routes require JWT authentication via `authenticate` middleware.

#### `routes/rentals.js`

All routes require JWT authentication via `authenticate` middleware.

### 5. Server Registration (`server.js`)

```javascript
const favoritesRoutes = require("./client-app/routes/favorites");
const rentalsRoutes = require("./client-app/routes/rentals");

app.use("/api/client/favorites", favoritesRoutes);
app.use("/api/client/rentals", rentalsRoutes);
```

## Flutter Implementation

### 1. API Repository Implementations

#### `favorites_repository_api.dart`

Implements `FavoritesRepository` interface with HTTP calls to backend.

**Methods:**

- `addFavorite(userId, carId)` → `POST /api/client/favorites`
- `removeFavorite(userId, carId)` → `DELETE /api/client/favorites/:carId`
- `getFavorites(userId)` → `GET /api/client/favorites`
- `isFavorite(userId, carId)` → `GET /api/client/favorites/check/:carId`
- `clearFavorites(userId)` → Batch delete all favorites
- `getFavoritesCount(userId)` → Count from loaded favorites

**Features:**

- JWT Bearer token authentication
- Comprehensive debug logging
- Error handling with meaningful messages
- Backend response parsing to `CarPreview` models

#### `rentals_repository_api.dart`

Implements `RentalsRepository` interface with HTTP calls to backend.

**Methods:**

- `addRental(...)` → `POST /api/client/rentals`
- `getRentals(userId)` → `GET /api/client/rentals`
- `getRentalById(rentalId)` → Fetch and filter from all rentals
- `getActiveRentals(userId)` → `GET /api/client/rentals/active`
- `updateRentalStatus(rentalId, status)` → `PUT /api/client/rentals/:id/status`
- `deleteRental(rentalId)` → Delete rental
- `getRentalsCount(userId)` → Count from loaded rentals

**Features:**

- JWT Bearer token authentication
- Comprehensive debug logging
- UUID to int hash conversion for compatibility
- Backend response parsing to `Rental` entities

### 2. Cubit Integration (`main.dart`)

```dart
const baseUrl = 'http://localhost:3000';
final sessionService = SessionService();

BlocProvider(
  create: (_) {
    final userId = SessionService.getCurrentUserIdAsInt() ?? 0;
    return FavoritesCubit(
      favoritesRepository: FavoritesRepositoryApi(
        baseUrl: baseUrl,
        sessionService: sessionService,
      ),
      userId: userId,
    )..loadFavorites();
  },
),

BlocProvider(
  create: (_) {
    final userId = SessionService.getCurrentUserIdAsInt() ?? 0;
    return RentalsCubit(
      rentalsRepository: RentalsRepositoryApi(
        baseUrl: baseUrl,
        sessionService: sessionService,
      ),
      userId: userId,
    )..loadRentals();
  },
),
```

## API Endpoints

### Base URL

- **Local (macOS):** `http://localhost:3000`
- **Network (iOS device):** `http://172.20.10.2:3000`

### Favorites Endpoints

| Method | Endpoint                             | Auth | Description               |
| ------ | ------------------------------------ | ---- | ------------------------- |
| POST   | `/api/client/favorites`              | ✅   | Add car to favorites      |
| DELETE | `/api/client/favorites/:carId`       | ✅   | Remove car from favorites |
| GET    | `/api/client/favorites`              | ✅   | Get all favorites         |
| GET    | `/api/client/favorites/check/:carId` | ✅   | Check if car is favorited |

### Rentals Endpoints

| Method | Endpoint                         | Auth | Description             |
| ------ | -------------------------------- | ---- | ----------------------- |
| POST   | `/api/client/rentals`            | ✅   | Create new rental       |
| GET    | `/api/client/rentals`            | ✅   | Get all user rentals    |
| GET    | `/api/client/rentals/active`     | ✅   | Get active rentals only |
| GET    | `/api/client/rentals/:id`        | ✅   | Get rental by ID        |
| PUT    | `/api/client/rentals/:id/status` | ✅   | Update rental status    |

## Authentication

All endpoints require JWT Bearer token authentication:

```
Authorization: Bearer <token>
```

Token is stored in `SessionService` after successful login/signup.

## Request/Response Examples

### Add Favorite

**Request:**

```http
POST /api/client/favorites
Authorization: Bearer <token>
Content-Type: application/json

{
  "carId": 123
}
```

**Response:**

```json
{
  "success": true,
  "message": "Favorite added successfully",
  "data": {
    "favorite": {
      "id": "uuid",
      "user_id": "uuid",
      "car_id": 123,
      "created_at": "2024-01-01T00:00:00.000Z"
    }
  }
}
```

### Create Rental

**Request:**

```http
POST /api/client/rentals
Authorization: Bearer <token>
Content-Type: application/json

{
  "carId": 123,
  "startDate": "2024-01-01T00:00:00.000Z",
  "endDate": "2024-01-07T00:00:00.000Z",
  "totalPrice": 350.00,
  "status": "active",
  "pickupLocation": "Downtown Office",
  "dropoffLocation": "Airport"
}
```

**Response:**

```json
{
  "success": true,
  "message": "Rental created successfully",
  "data": {
    "rental": {
      "id": "uuid",
      "customer_id": "uuid",
      "car_id": 123,
      "start_date": "2024-01-01T00:00:00.000Z",
      "end_date": "2024-01-07T00:00:00.000Z",
      "total_price": 350.0,
      "status": "active",
      "pickup_location": "Downtown Office",
      "dropoff_location": "Airport",
      "created_at": "2024-01-01T00:00:00.000Z"
    }
  }
}
```

## Testing

### Prerequisites

1. Backend server running on port 3000
2. Database schema applied to Supabase
3. User logged in with valid JWT token

### Test Flow

1. **Login:** Use existing credentials or create new account
2. **Add Favorite:** Tap heart icon on a car
3. **View Favorites:** Navigate to favorites screen
4. **Create Rental:** Book a car with dates and locations
5. **View Rentals:** Navigate to rentals screen
6. **Update Status:** Complete or cancel a rental

### Debug Logs

All API operations log to console with prefixes:

- `🔵` - Request initiated
- `📡` - Response received
- `✅` - Success
- `❌` - Error

## Migration Notes

### UUID vs Integer IDs

- **Backend:** Uses UUID for all primary keys
- **Flutter:** Uses integer hashes of UUIDs for backward compatibility
- **Limitation:** Update/delete operations may need refactoring to use UUIDs

### Future Improvements

1. Store UUID strings in Flutter models instead of integer hashes
2. Add pagination for large datasets
3. Implement real-time updates using WebSockets
4. Add offline support with local SQLite cache
5. Implement background sync

## Files Modified/Created

### Backend

- ✅ `/BACKEND/database_schema.sql` - Created tables and indexes
- ✅ `/BACKEND/client-app/services/favoritesService.js` - Created
- ✅ `/BACKEND/client-app/services/rentalsService.js` - Created
- ✅ `/BACKEND/client-app/controllers/favoritesController.js` - Created
- ✅ `/BACKEND/client-app/controllers/rentalsController.js` - Created
- ✅ `/BACKEND/client-app/routes/favorites.js` - Created
- ✅ `/BACKEND/client-app/routes/rentals.js` - Created
- ✅ `/BACKEND/server.js` - Updated (registered new routes)

### Flutter

- ✅ `/CLIENT/lib/data/repos/api/favorites_repository_api.dart` - Created
- ✅ `/CLIENT/lib/data/repos/api/rentals_repository_api.dart` - Created
- ✅ `/CLIENT/lib/main.dart` - Updated (use API repositories)

## Status

✅ Backend implementation complete
✅ Flutter implementation complete
✅ All compilation errors resolved
✅ Backend server running with new routes
⏳ Ready for testing
