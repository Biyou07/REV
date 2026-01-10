// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rev Agency';

  @override
  String get logIn => 'Log In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get agencyName => 'Agency Name';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get createAccount => 'Create Account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get creatingAccount => 'Creating account...';

  @override
  String get loginSuccess => 'Login successful';

  @override
  String get signupSuccess => 'Sign up successful';

  @override
  String get agencyNameHint => 'e.g. Atlas Rent Cars';

  @override
  String get agencyNameHelper => 'This name will be visible to customers';

  @override
  String get emailHelper => 'Use your business email address';

  @override
  String get cars => 'Cars';

  @override
  String get carManagement => 'Car Management';

  @override
  String get addCar => 'Add Car';

  @override
  String get editCar => 'Edit Car';

  @override
  String get deleteCar => 'Delete Car';

  @override
  String get viewCar => 'View Car';

  @override
  String get searchCars => 'Search cars...';

  @override
  String get allCars => 'All Cars';

  @override
  String carsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cars found',
      one: '1 car found',
      zero: 'No cars found',
    );
    return '$_temp0';
  }

  @override
  String get type => 'Type';

  @override
  String get status => 'Status';

  @override
  String get available => 'Available';

  @override
  String get rented => 'Rented';

  @override
  String get maintenance => 'Maintenance';

  @override
  String get reserved => 'Reserved';

  @override
  String get notAvailable => 'Not Available';

  @override
  String get carDetails => 'Car Details';

  @override
  String get specifications => 'Specifications';

  @override
  String get pricing => 'Pricing';

  @override
  String get pricePerDay => 'Price per Day';

  @override
  String get year => 'Year';

  @override
  String get seats => 'Seats';

  @override
  String get passengers => 'Passengers';

  @override
  String get doors => 'Doors';

  @override
  String get transmission => 'Transmission';

  @override
  String get automatic => 'Automatic';

  @override
  String get manual => 'Manual';

  @override
  String get fuel => 'Fuel';

  @override
  String get fuelType => 'Fuel Type';

  @override
  String get petrol => 'Petrol';

  @override
  String get diesel => 'Diesel';

  @override
  String get electric => 'Electric';

  @override
  String get hybrid => 'Hybrid';

  @override
  String get airConditioning => 'Air Conditioning';

  @override
  String get gps => 'GPS';

  @override
  String get sedan => 'Sedan';

  @override
  String get suv => 'SUV';

  @override
  String get truck => 'Truck';

  @override
  String get van => 'Van';

  @override
  String get carDeletedSuccess => 'Car deleted successfully';

  @override
  String get deleteCarConfirmation =>
      'Are you sure you want to delete this car?';

  @override
  String get carAddedSuccess => 'Car added successfully';

  @override
  String get carUpdatedSuccess => 'Car updated successfully';

  @override
  String get requests => 'Requests';

  @override
  String get rentalRequests => 'Rental Requests';

  @override
  String get requestDetails => 'Request Details';

  @override
  String get pending => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get completed => 'Completed';

  @override
  String get active => 'Active';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get complete => 'Complete';

  @override
  String get view => 'View';

  @override
  String get customerInfo => 'Customer Information';

  @override
  String get customerName => 'Customer Name';

  @override
  String get rentalPeriod => 'Rental Period';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get duration => 'Duration';

  @override
  String get days => 'days';

  @override
  String get totalPrice => 'Total Price';

  @override
  String get numberOfDays => 'Number of Days';

  @override
  String get locationDetails => 'Location Details';

  @override
  String get pickupLocation => 'Pickup Location';

  @override
  String get returnLocation => 'Return Location';

  @override
  String get rejectionReasonRequired => 'Please provide a rejection reason';

  @override
  String requestsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests found',
      one: '1 request found',
      zero: 'No requests found',
    );
    return '$_temp0';
  }

  @override
  String get dashboard => 'Dashboard';

  @override
  String get overview => 'Overview';

  @override
  String get totalCars => 'Total Cars';

  @override
  String get totalRequests => 'Total Requests';

  @override
  String get activeRentals => 'Active Rentals';

  @override
  String get revenue => 'Revenue';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get agencyDetails => 'Agency Details';

  @override
  String get license => 'License';

  @override
  String get statistics => 'Statistics';

  @override
  String get averageRating => 'Average Rating';

  @override
  String get reviews => 'Reviews';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get logOut => 'Log Out';

  @override
  String get logOutTitle => 'Log Out';

  @override
  String get logOutConfirmation => 'Are you sure you want to log out?';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get failedToLoadProfile => 'Failed to load profile';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get arabic => 'Arabic';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get lightBackground => 'Light background';

  @override
  String get darkBackground => 'Dark background';

  @override
  String get followSystemSetting => 'Follow system setting';

  @override
  String get home => 'Home';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get confirm => 'Confirm';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get loading => 'Loading...';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get sort => 'Sort';

  @override
  String get noDataAvailable => 'No data available';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get tryAgain => 'Try again';
}
