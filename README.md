# REV

Rev is a modern mobile application built with Flutter to simplify and digitalize car rental services in Algeria. It aims to solve the problem of unreliable and inefficient car rental software by providing a clean, fast, and user-friendly experience for both customers and agencies.

## Car Rental Screens Implementation

This project includes two fully implemented car rental screens matching the design specifications:

### Screens Implemented

1. **CarDetailsScreen** - Display detailed information about a rental car including:
   - Large hero image with back button and favorite toggle
   - Car specifications (max speed, seating, fuel, air conditioning)
   - Provider information with ratings
   - Description section
   - Sticky bottom bar with price and Continue CTA button

2. **MyRentalsScreen** - List of user's car rentals with:
   - App bar with title
   - Rental cards showing car details, dates, routes, and pricing
   - Status chips (Active, Completed, Cancelled)
   - Action buttons (View, Modify, Delete)
   - Bottom navigation bar with 4 icons
   - Empty state when no rentals exist

### Features

- ✅ Hero animations for smooth image transitions
- ✅ Favorite/unfavorite functionality with heart icon
- ✅ Delete confirmation dialog with snackbar feedback
- ✅ Modify rental placeholder
- ✅ Empty state handling
- ✅ Provider state management
- ✅ Responsive and pixel-perfect UI matching design specs
- ✅ Widget tests for screen rendering and interactions

### Design Specifications

- **Background**: Dark near-black (#0B0B0D)
- **Primary Accent**: Purple (#7A3BE6)
- **Cards**: Dark (#121216) with rounded corners (12-18px radius)
- **Status Colors**: 
  - Active: Green (#2ECC71)
  - Completed: Gray (#95A5A6)
  - Cancelled: Red (#E74C3C)
- **Typography**: System fonts with appropriate weights and sizes

### Running the App

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Run the app:
   ```bash
   flutter run
   ```

3. The app will start on the MyRentalsScreen showing 3 sample rental cars.

### Project Structure

```
lib/
├── models/
│   └── rental.dart                           # Rental data model
├── providers/
│   └── rental_provider.dart                  # State management with Provider
├── data/
│   └── sample_rentals.dart                   # Sample rental data
├── views/
│   └── screens/
│       ├── rentals/
│       │   ├── car_details_screen.dart       # Car details page
│       │   └── my_rentals_screen.dart        # My rentals list page
│       ├── welcome/
│       │   ├── splash_screen.dart
│       │   └── welcome_screen.dart
│       └── homescreen/
│           └── home_screen.dart
└── main.dart                                 # App entry point with routing

test/
└── my_rentals_screen_test.dart               # Widget tests

assets/images/
├── cars pics/
│   ├── bmw.jpg                               # Car rental images
│   ├── lambo.jpg
│   └── truck.jpg
└── design/
    ├── page1*.png                            # Design reference images
    └── page2*.png
```

### Testing

Run the widget tests:
```bash
flutter test
```

The test suite includes:
- Rendering rental cards with sample data
- Delete functionality with confirmation
- Empty state display
- Navigation to car details

### Customizing Assets

To replace the sample car images:

1. Add your images to `assets/images/cars pics/`
2. Update `lib/data/sample_rentals.dart` with the new asset paths
3. Run `flutter pub get` if needed

Example:
```dart
Rental(
  id: '1',
  // ... other fields
  imageAsset: 'assets/images/cars pics/my_car_image.jpg',
)
```

**Current car images:**
- `bmw.jpg` - BMW M3 2021
- `lambo.jpg` - Lamborghini Huracán
- `truck.jpg` - Ford F-150

### Navigation

- **MyRentalsScreen** → Tap "View" → **CarDetailsScreen**
- **CarDetailsScreen** → Back arrow → **MyRentalsScreen**
- **CarDetailsScreen** → "Continue" button → (Book booking flow - placeholder)

### Dependencies

- `provider` - State management
- `intl` - Date and currency formatting
- `google_fonts` - Custom fonts support

### Next Steps

Future enhancements could include:
- Integration with real backend API
- Booking flow implementation
- User authentication
- Payment integration
- Search and filter functionality
- More detailed car specifications