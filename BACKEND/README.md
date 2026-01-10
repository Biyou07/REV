# Car Rental Backend - Folder Structure

This backend serves two separate applications:

- **Client App**: Customer-facing APIs for browsing cars, making reservations, and leaving reviews
- **Agency App**: Agency-facing APIs for managing cars, viewing reservations, and updating rental status

## Folder Structure

```
car-rental-backend/
├─ README.md                     # Project documentation
├─ package.json                  # Project dependencies
├─ .env                          # Environment variables (not committed to git)
├─ .env.example                  # Example environment variables
├─ server.js                     # Main entry point for Express server
│
├─ config/                       # Application configuration
│   ├─ db.js                     # Database connection (PostgreSQL/Supabase)
│   └─ index.js                  # Load env vars and other configs
│
├─ shared/                       # Shared code between client & agency apps
│   ├─ models/                   # Database models / ORM schemas
│   │   ├─ user.js               # User model
│   │   ├─ car.js                # Car model
│   │   ├─ rental.js             # Rental/Reservation model
│   │   └─ review.js             # Review model
│   │
│   ├─ enums/                    # Enums for statuses, roles, categories
│   │   ├─ userRole.js           # User roles (customer, agency, admin)
│   │   ├─ rentalStatus.js       # Rental statuses (pending, confirmed, completed, cancelled)
│   │   └─ carCategory.js        # Car categories (daily commute, family, business, etc.)
│   │
│   └─ utils/                    # Helper functions & validation
│       ├─ validators.js         # Common validation functions
│       └─ helpers.js            # Utility helper functions
│
├─ client-app/                   # Customer-facing APIs
│   ├─ routes/                   # Route definitions
│   │   ├─ users.js              # User routes (register, login, profile)
│   │   ├─ cars.js               # Car browsing routes
│   │   ├─ rentals.js            # Rental/reservation routes
│   │   └─ reviews.js            # Review routes
│   │
│   ├─ controllers/              # Business logic for routes
│   │   ├─ usersController.js    # User-related request handlers
│   │   ├─ carsController.js     # Car browsing request handlers
│   │   ├─ rentalsController.js  # Rental request handlers
│   │   └─ reviewsController.js  # Review request handlers
│   │
│   ├─ services/                 # Core business logic
│   │   ├─ usersService.js       # User business logic
│   │   ├─ carsService.js        # Car search and filtering logic
│   │   └─ rentalsService.js     # Rental creation and management logic
│   │
│   └─ middlewares/              # Auth, validation, error handling
│       ├─ auth.js               # Authentication middleware
│       ├─ validation.js         # Request validation middleware
│       └─ errorHandler.js       # Error handling middleware
│
├─ agency-app/                   # Agency-facing APIs
│   ├─ routes/                   # Route definitions
│   │   ├─ users.js              # Agency user routes
│   │   ├─ cars.js               # Car management routes (CRUD)
│   │   ├─ rentals.js            # Rental management routes
│   │   └─ notifications.js      # Notification routes
│   │
│   ├─ controllers/              # Business logic for routes
│   │   ├─ usersController.js    # Agency user request handlers
│   │   ├─ carsController.js     # Car management request handlers
│   │   ├─ rentalsController.js  # Rental management request handlers
│   │   └─ notificationsController.js  # Notification handlers
│   │
│   ├─ services/                 # Core business logic
│   │   ├─ usersService.js       # Agency user business logic
│   │   ├─ carsService.js        # Car CRUD operations
│   │   └─ rentalsService.js     # Rental management logic
│   │
│   └─ middlewares/              # Auth, validation, error handling
│       ├─ auth.js               # Agency authentication middleware
│       ├─ validation.js         # Agency request validation
│       └─ errorHandler.js       # Error handling middleware
│
├─ uploads/                      # File uploads (car images, documents)
│   ├─ cars/                     # Car images
│   └─ documents/                # User documents
│
└─ tests/                        # Unit & integration tests
    ├─ client/                   # Tests for client app
    │   ├─ users.test.js
    │   ├─ cars.test.js
    │   └─ rentals.test.js
    │
    └─ agency/                   # Tests for agency app
        ├─ users.test.js
        ├─ cars.test.js
        └─ rentals.test.js
```

## Technology Stack

- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: PostgreSQL / Supabase
- **ORM**: (To be decided - Prisma, Sequelize, or TypeORM)

## Getting Started

1. Install dependencies:

   ```bash
   npm install
   ```

2. Set up environment variables:

   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

3. Run database migrations:

   ```bash
   npm run migrate
   ```

4. Start the development server:
   ```bash
   npm run dev
   ```

## API Endpoints

### Client App

- `POST /api/client/users/register` - User registration
- `POST /api/client/users/login` - User login
- `GET /api/client/cars` - Browse available cars
- `POST /api/client/rentals` - Create rental reservation
- `POST /api/client/reviews` - Submit car review

### Agency App

- `POST /api/agency/users/register` - Agency registration
- `POST /api/agency/users/login` - Agency login
- `POST /api/agency/cars` - Add new car
- `PUT /api/agency/cars/:id` - Update car details
- `GET /api/agency/rentals` - View all rentals
- `PATCH /api/agency/rentals/:id/status` - Update rental status

## Car Categories

Based on your existing Flutter app, the following categories are supported:

- daily commute
- family
- business
- adventure / off-road
- vacation
- luxury / vip
- event
- airport transfer
