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
  String get manageFleet => 'Manage Your Fleet';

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
  String get rememberMe => 'Remember me';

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
  String get rentalRequested => 'Rental Requested';

  @override
  String get rentalApproved => 'Rental Approved';

  @override
  String get rentalActivated => 'Rental Activated';

  @override
  String get rentalCompleted => 'Rental Completed';

  @override
  String get rentalCancelled => 'Rental Cancelled';

  @override
  String get rentalModified => 'Rental Modified';

  @override
  String get rentalRejected => 'Rental Rejected';

  @override
  String get rentalOverdue => 'Rental Overdue';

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
  String get noReviewsYet => 'No reviews yet';

  @override
  String get beTheFirst => 'Be the first to review this car after renting it!';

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
  String get optional => 'Optional';

  @override
  String get agencyAddress => 'Agency address';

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

  @override
  String get carsAvailable => 'Cars Available';

  @override
  String get carsRented => 'Cars Rented';

  @override
  String get carsReserved => 'Cars Reserved';

  @override
  String get pendingApprovals => 'Pending Approvals';

  @override
  String get overdueRentals => 'Overdue Rentals';

  @override
  String get avgRating => 'Avg Rating';

  @override
  String get reviewsCount => 'Reviews Count';

  @override
  String get dzd => 'DZD';

  @override
  String get noRecentActivity => 'No recent activity';

  @override
  String get errorLoadingStats => 'Error loading stats';

  @override
  String ago(String time, String unit) {
    return '$time$unit ago';
  }

  @override
  String get minutesUnit => 'm';

  @override
  String get hoursUnit => 'h';

  @override
  String get actionRequested => 'Requested';

  @override
  String get actionApproved => 'Approved';

  @override
  String get actionActivated => 'Activated';

  @override
  String get actionCompleted => 'Completed';

  @override
  String get actionCancelled => 'Cancelled';

  @override
  String get actionModified => 'Modified';

  @override
  String get actionRejected => 'Rejected';

  @override
  String get actionOverdue => 'Overdue';

  @override
  String get add => 'Add';

  @override
  String get addNewCar => 'Add New Car';

  @override
  String get basicInformation => 'Basic Information';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get brandRequired => 'Brand is required';

  @override
  String get modelRequired => 'Model is required';

  @override
  String get required => 'Required';

  @override
  String get invalidYear => 'Invalid year';

  @override
  String get licensePlateRequired => 'License plate is required';

  @override
  String get categoryType => 'Category & Type';

  @override
  String get bodyType => 'Body Type';

  @override
  String get invalid => 'Invalid';

  @override
  String get pricingDzd => 'Pricing (DZD)';

  @override
  String get oneDayPrice => '1 Day Price';

  @override
  String get threeDaysPrice => '3 Days Price (Optional)';

  @override
  String get sevenDaysPrice => '7 Days Price (Optional)';

  @override
  String get leaveEmptyForBase => 'Leave empty to use 1-day price';

  @override
  String get availability => 'Availability';

  @override
  String get descriptionOptional => 'Description (Optional)';

  @override
  String get addDescriptionHint => 'Add any additional details about the car';

  @override
  String get images => 'Images';

  @override
  String get uploadImagesHint =>
      'Upload up to 10 images. The first image will be the main cover.';

  @override
  String get addImages => 'Add Images';

  @override
  String get dailyCommute => 'Daily Commute';

  @override
  String get family => 'Family';

  @override
  String get business => 'Business';

  @override
  String get adventureOffRoad => 'Adventure / Off-road';

  @override
  String get vacation => 'Vacation';

  @override
  String get luxuryVip => 'Luxury / VIP';

  @override
  String get event => 'Event';

  @override
  String get airportTransfer => 'Airport Transfer';

  @override
  String get hatchback => 'Hatchback';

  @override
  String get coupe => 'Coupe';

  @override
  String get convertible => 'Convertible';

  @override
  String get minivan => 'Minivan';

  @override
  String get crossover => 'Crossover';

  @override
  String get pickup => 'Pickup';

  @override
  String get wagon => 'Wagon';

  @override
  String get jeep => 'Jeep';

  @override
  String get sport => 'Sport';

  @override
  String get microcar => 'Microcar';

  @override
  String get other => 'Other';

  @override
  String get gasoline => 'Gasoline';

  @override
  String get color => 'Color';

  @override
  String get myFleet => 'My Fleet';

  @override
  String get searchByBrandModel => 'Search by brand or model...';

  @override
  String get changeStatus => 'Change Status';

  @override
  String changeStatusFor(Object brand, Object model) {
    return 'Change status for $brand $model';
  }

  @override
  String deleteCarConfirm(Object brand, Object model) {
    return 'Are you sure you want to delete $brand $model?';
  }

  @override
  String statusChangedTo(Object status) {
    return 'Status changed to $status';
  }

  @override
  String get noCarsFound => 'No cars found';

  @override
  String get addFirstCar => 'Add your first car to get started';

  @override
  String get errorLoadingCars => 'Error Loading Cars';

  @override
  String get searchRequestsHint => 'Search by car or user name...';

  @override
  String get selectDateRange => 'Select Date Range';

  @override
  String get noRequestsFound => 'No requests found';

  @override
  String get tryAdjustFilters => 'Try adjusting your filters';

  @override
  String get rejectionReason => 'Rejection Reason';

  @override
  String get approveRequest => 'Approve Request';

  @override
  String get rejectRequest => 'Reject Request';

  @override
  String get completeRental => 'Complete Rental';

  @override
  String approveRequestConfirm(Object carName) {
    return 'Approve rental request for $carName?\n\nThe car status will be changed to \"Rented\".';
  }

  @override
  String get confirmAndRent => 'Confirm & Rent';

  @override
  String rejectRequestConfirm(Object carName) {
    return 'Reject rental request for $carName?';
  }

  @override
  String completeRentalConfirm(Object carName) {
    return 'Mark rental as completed for $carName?\n\nThe car status will be changed to \"Available\".';
  }

  @override
  String get fullName => 'Full Name';

  @override
  String get requestInformation => 'Request Information';

  @override
  String get pricingSummary => 'Pricing Summary';

  @override
  String get requestIdLabel => 'Request ID';

  @override
  String get created => 'Created';

  @override
  String get lastUpdated => 'Last Updated';

  @override
  String get carName => 'Car Name';

  @override
  String get licensePlate => 'License Plate';

  @override
  String get failedToLoadRequest => 'Failed to load request details';

  @override
  String get welcomeToRev => 'Welcome to Rev Agency';

  @override
  String get loginToContinue => 'Login to continue managing your fleet';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get enterNewPassword => 'Enter your new password (min 6 characters)';

  @override
  String get reenterNewPassword => 'Re-enter your new password';

  @override
  String get rentalPrice => 'Rental Price';

  @override
  String get description => 'Description';

  @override
  String get noDescription => 'No description available.';

  @override
  String get carReviewed => 'Car Reviewed';

  @override
  String reviewDetails(Object rating) {
    return 'Rating: $rating/5';
  }
}
