# Agency Backend & Repositories Implementation Summary

## Overview

Complete backend API and Flutter repository layer implementation for agency features.

## Backend Implementation (Node.js/Express)

### 1. Cars Management API

**Location**: `/BACKEND/agency-app/`

**Service** (`services/carsService.js`):

- `getCarsByAgencyId(agencyId)` - Get all cars for an agency
- `getCarById(carId, agencyId)` - Get specific car
- `createCar(carData, agencyId)` - Create new car listing
- `updateCar(carId, carData, agencyId)` - Update car details
- `deleteCar(carId, agencyId)` - Delete car and images

**Controller** (`controllers/carsController.js`):

- POST `/api/agency/cars` - Create car
- GET `/api/agency/cars` - List all agency cars
- GET `/api/agency/cars/:id` - Get car details
- PUT `/api/agency/cars/:id` - Update car
- DELETE `/api/agency/cars/:id` - Delete car

**Features**:

- Authorization check via `req.user.agency_id`
- Automatic image deletion when car is deleted
- JSONB support for pricing and location arrays
- Full CRUD operations

### 2. Rentals Management API

**Location**: `/BACKEND/agency-app/`

**Service** (`services/rentalsService.js`):

- `getRentalsByAgencyId(agencyId)` - Get all rental requests for agency's cars
- `getRentalById(rentalId, agencyId)` - Get specific rental with customer and car details
- `updateRentalStatus(rentalId, status, agencyId)` - Approve/reject/complete rentals
- `getRentalStats(agencyId)` - Dashboard statistics (counts, revenue)

**Controller** (`controllers/rentalsController.js`):

- GET `/api/agency/rentals` - List rental requests
- GET `/api/agency/rentals/:id` - Get rental details
- PATCH `/api/agency/rentals/:id/status` - Update status
- GET `/api/agency/rentals/stats` - Get statistics

**Supported Status Values**:

- `pending_approval` - Waiting for agency action
- `approved` - Agency approved
- `rejected` - Agency rejected
- `active` - Currently ongoing
- `completed` - Finished
- `cancelled` - Cancelled by customer or agency

### 3. Authentication Updates

**JWT Token Enhancement**:

- Modified `/BACKEND/client-app/services/authService.js`
- Token now includes `agency_id` for agency users
- Signup creates both user and agency records
- Login fetches agency_id from agencies table

**Agency Middleware** (`middlewares/auth.js`):

- Verifies JWT token
- Checks for `role === 'agency'`
- Attaches `agency_id` to `req.user`

### 4. Server Configuration

**Updated** `/BACKEND/server.js`:

```javascript
// Added agency routes
app.use(`${config.api.agencyPrefix}/cars`, agencyCarsRoutes);
app.use(`${config.api.agencyPrefix}/rentals`, agencyRentalsRoutes);
```

**Endpoints Available**:

- `/api/agency/cars/*` - Car management
- `/api/agency/rentals/*` - Rental management

## Flutter Repository Layer

### 1. Cars Repository

**Files**:

- `/AGENCY/lib/data/repos/cars_repository.dart` - Interface
- `/AGENCY/lib/data/repos/cars_repository_impl.dart` - Implementation

**Methods**:

- `getCars()` - Fetch all agency cars
- `getCarById(carId)` - Get specific car
- `createCar(carData)` - Add new car
- `updateCar(carId, carData)` - Update car
- `deleteCar(carId)` - Remove car

**Features**:

- Automatic JWT token injection
- Error handling with descriptive messages
- Debug logging for all operations

### 2. Rentals Repository

**Files**:

- `/AGENCY/lib/data/repos/rentals_repository.dart` - Interface
- `/AGENCY/lib/data/repos/rentals_repository_impl.dart` - Implementation

**Methods**:

- `getRentals()` - Fetch all rental requests
- `getRentalById(rentalId)` - Get rental details
- `updateRentalStatus(rentalId, status)` - Approve/reject
- `getRentalStats()` - Get statistics for dashboard

**Response Data**:
Rentals include:

- Customer info (name, email, phone, license)
- Car details (brand, model, images)
- Rental dates and pricing
- Pickup/return locations
- Current status

### 3. Dashboard Repository

**Files**:

- `/AGENCY/lib/data/repos/dashboard_repository.dart` - Interface
- `/AGENCY/lib/data/repos/dashboard_repository_impl.dart` - Implementation

**Methods**:

- `getDashboardStats()` - Get comprehensive stats

**Stats Returned**:

- `total_rentals` - All-time rental count
- `pending_requests` - Awaiting approval
- `active_rentals` - Currently ongoing
- `completed_rentals` - Finished count
- `total_revenue` - Total earnings
- `pending_revenue` - Expected earnings

## Database Schema Requirements

### Users Table

Must have `role` field to differentiate customer vs agency users.

### Agencies Table

```sql
- id (UUID)
- user_id (UUID) - Foreign key to users
- name (VARCHAR)
- address (VARCHAR)
- phone (VARCHAR)
- email (VARCHAR)
```

### Cars Table

Must have `agency_id` foreign key to agencies table.

### Rentals Table

Links to cars table which has `agency_id`.

## Usage Example

### Backend Setup

1. Ensure environment variables are set in `.env`
2. Run `npm install` in /BACKEND
3. Start server: `node server.js`
4. Backend will be available on `http://localhost:3000`

### Flutter Integration

```dart
// Initialize repositories
final carsRepo = CarsRepositoryImpl();
final rentalsRepo = RentalsRepositoryImpl();
final dashboardRepo = DashboardRepositoryImpl();

// Fetch cars
final cars = await carsRepo.getCars();

// Get rental requests
final rentals = await rentalsRepo.getRentals();

// Approve a rental
await rentalsRepo.updateRentalStatus(rentalId, 'approved');

// Get dashboard stats
final stats = await dashboardRepo.getDashboardStats();
```

## Authentication Flow

1. **Agency Signup**:

   - POST `/api/client/users/register` with `role: 'agency'`
   - Creates user record + agency record
   - Returns JWT with `agency_id` included

2. **Agency Login**:

   - POST `/api/client/users/login`
   - Fetches `agency_id` from agencies table
   - Returns JWT with `agency_id`

3. **Authenticated Requests**:
   - Include `Authorization: Bearer <token>` header
   - Backend validates token and extracts `agency_id`
   - All operations scoped to that agency

## Security Features

- JWT token required for all endpoints
- Role-based access control (must be `agency` role)
- Agency can only access their own cars and rental requests
- Database queries scoped by `agency_id`

## Next Steps

To use these repositories:

1. Create BLoC/Cubit classes for state management
2. Connect repositories to UI screens
3. Handle loading, success, and error states
4. Add form validation for car creation/editing
5. Implement confirmation dialogs for deletions

## Files Modified/Created

### Backend Files

- ✅ `/BACKEND/agency-app/services/carsService.js`
- ✅ `/BACKEND/agency-app/services/rentalsService.js`
- ✅ `/BACKEND/agency-app/controllers/carsController.js`
- ✅ `/BACKEND/agency-app/controllers/rentalsController.js`
- ✅ `/BACKEND/agency-app/routes/cars.js`
- ✅ `/BACKEND/agency-app/routes/rentals.js`
- ✅ `/BACKEND/agency-app/middlewares/auth.js`
- ✅ `/BACKEND/agency-app/middlewares/errorHandler.js`
- ✅ `/BACKEND/client-app/services/authService.js` (updated)
- ✅ `/BACKEND/client-app/services/usersService.js` (updated)
- ✅ `/BACKEND/server.js` (updated)

### Flutter Files

- ✅ `/AGENCY/lib/data/repos/cars_repository.dart`
- ✅ `/AGENCY/lib/data/repos/cars_repository_impl.dart`
- ✅ `/AGENCY/lib/data/repos/rentals_repository.dart`
- ✅ `/AGENCY/lib/data/repos/rentals_repository_impl.dart`
- ✅ `/AGENCY/lib/data/repos/dashboard_repository.dart`
- ✅ `/AGENCY/lib/data/repos/dashboard_repository_impl.dart`

---

**Implementation Complete**: Backend API and Flutter repositories are ready for integration with UI screens.
