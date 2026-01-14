// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'REV';

  @override
  String get findYourDrive => 'Find Your Drive';

  @override
  String get signUp => 'Sign Up';

  @override
  String get logIn => 'Log In';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get delete => 'Delete';

  @override
  String get view => 'View';

  @override
  String get modify => 'Modify';

  @override
  String get selectPickupLocation => 'Select Pickup Location';

  @override
  String get selectReturnLocation => 'Select Return Location';

  @override
  String get rentalConfirmedSuccessfully => 'Rental confirmed successfully';

  @override
  String get rentalDetails => 'Rental Details';

  @override
  String get pickupDate => 'Pickup Date';

  @override
  String get returnDate => 'Return Date';

  @override
  String durationDays(int count) {
    return '$count days';
  }

  @override
  String get durationPriceUpdateInfo => 'Price will update based on duration';

  @override
  String get pickupLocation => 'Pickup Location';

  @override
  String get returnLocation => 'Return Location';

  @override
  String get priceSummary => 'Price Summary';

  @override
  String get baseRatePerDay => 'Base Rate Per Day';

  @override
  String get numberOfDays => 'Number of Days';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get taxesAndFees => 'Taxes and Fees';

  @override
  String get totalPrice => 'Total Price';

  @override
  String get willCalculateAutomatically => 'Will calculate automatically';

  @override
  String get confirm => 'Confirm';

  @override
  String get datePlaceholder => 'Select date';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get firstName => 'First name';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signIn => 'Sign in';

  @override
  String get emailDriversLicenseHint =>
      'Enter your first name as it appears in your driver\'s licence';

  @override
  String get lastNameDriversLicenseHint =>
      'Enter your last name as it appears in your driver\'s licence';

  @override
  String get profile => 'Profile';

  @override
  String get noUserDataAvailable => 'No user data available';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get name => 'Name';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get statistics => 'Statistics';

  @override
  String get total => 'Total';

  @override
  String get rentals => 'Rentals';

  @override
  String get active => 'Active';

  @override
  String get ongoing => 'Ongoing';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get late => 'Late';

  @override
  String get overdue => 'Overdue';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get lightBackground => 'Light background';

  @override
  String get dark => 'Dark';

  @override
  String get darkBackground => 'Dark background';

  @override
  String get system => 'System';

  @override
  String get followSystemSetting => 'Follow system setting';

  @override
  String get language => 'Language';

  @override
  String get changePassword => 'Change Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get passwordChangedSuccessfully => 'Password changed successfully';

  @override
  String get logOut => 'Log Out';

  @override
  String get areYouSureLogout => 'Are you sure you want to log out?';

  @override
  String get filters => 'Filters';

  @override
  String get brand => 'Brand';

  @override
  String get model => 'Model';

  @override
  String get yearRange => 'Year Range';

  @override
  String get fuelType => 'Fuel Type';

  @override
  String get seatsRange => 'Seats Range';

  @override
  String get seats => 'Seats';

  @override
  String get pricePerDay => 'Price per Day (DA)';

  @override
  String get da => 'DZD';

  @override
  String get category => 'Category';

  @override
  String get clearAllFilters => 'Clear All Filters';

  @override
  String get home => 'home';

  @override
  String get favorite => 'favorite';

  @override
  String get myRentals => 'Rentals';

  @override
  String get noUserData => 'No user data available';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get failedToLoadCars => 'Failed to load cars';

  @override
  String get retry => 'Retry';

  @override
  String get optional => 'Optional';

  @override
  String get creatingAccount => 'Creating…';

  @override
  String get createAccount => 'Create an account';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get youreAllCaughtUp => 'You\'re all caught up!';

  @override
  String get markRead => 'Mark read';

  @override
  String get deleteNotificationTitle => 'Delete Notification';

  @override
  String get deleteNotificationConfirm =>
      'Are you sure you want to delete this notification?';

  @override
  String get clearAllNotificationsTitle => 'Clear All Notifications';

  @override
  String get clearAllNotificationsConfirm =>
      'Are you sure you want to delete all notifications?';

  @override
  String get noCarsFound => 'No cars found';

  @override
  String get searchCarsHint => 'Search cars...';

  @override
  String get filterBrand => 'Brand';

  @override
  String get filterModel => 'Model';

  @override
  String get filterFuelType => 'Fuel Type';

  @override
  String get filterCategory => 'Category';

  @override
  String get noCarsAvailable => 'No cars available';

  @override
  String get noCarData => 'No car data available';

  @override
  String get taxesFeesIncluded => 'Taxes and fees included';

  @override
  String get rentalProvider => 'Rental Provider';

  @override
  String get reviews => 'reviews';

  @override
  String get noDescription => 'No description available';

  @override
  String get noRentalsYet => 'No rentals yet';

  @override
  String get rentalDeletedSuccess => 'Rental deleted successfully';

  @override
  String get deleteRental => 'Delete Rental?';

  @override
  String get areYouSureDeleteRental =>
      'Are you sure you want to delete this rental? This action cannot be undone.';

  @override
  String get rentalDeletedSuccessfully => 'Rental deleted successfully';

  @override
  String get modifyRentalComingSoon => 'Modify rental feature coming soon';

  @override
  String get myFavorites => 'My Favorites';

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get addCarsToFavorites => 'Add cars to favorites from car details';

  @override
  String get searchAnywhere => 'search anywhere';

  @override
  String get searchCars => 'Search Cars';

  @override
  String get dzd => 'DZD';

  @override
  String get forText => 'for';

  @override
  String get day => 'day';

  @override
  String get days => 'days';

  @override
  String get select => 'Select';

  @override
  String get continueButton => 'Continue';

  @override
  String get change => 'Change';

  @override
  String get changing => 'Changing...';

  @override
  String get logOutTitle => 'Log Out';

  @override
  String get logOutConfirmation => 'Are you sure you want to log out?';

  @override
  String get imageNotAvailable => 'Image not available';

  @override
  String get addedToFavorites => 'Added to favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get description => 'Description';

  @override
  String get transmission => 'Transmission';

  @override
  String get year => 'Year';

  @override
  String get fuelTypeAttr => 'Fuel Type';

  @override
  String get doors => 'Doors';

  @override
  String get notAvailable => 'N/A';

  @override
  String get rentalUpdatedSuccessfully => 'Rental updated successfully';

  @override
  String get edit => 'Edit';

  @override
  String get rentalPeriod => 'Rental Period';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get locations => 'Locations';

  @override
  String get dropoffLocation => 'Dropoff Location';

  @override
  String get pricing => 'Pricing';

  @override
  String get lastName => 'Last Name';

  @override
  String get phone => 'Phone';

  @override
  String get license => 'License Number';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get agency => 'Agency';

  @override
  String get bodyType => 'Body Type';

  @override
  String get color => 'Color';

  @override
  String get leaveReview => 'Leave a Review';

  @override
  String get editReview => 'Edit Review';

  @override
  String get reviewTitle => 'How was your experience?';

  @override
  String get rating => 'Rating';

  @override
  String get reviewComment => 'Comment (optional)';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get reviewSubmitted => 'Review submitted successfully';

  @override
  String get pleaseSelectRating => 'Please select a rating';

  @override
  String get customerReviews => 'Customer Reviews';

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get beTheFirst => 'Be the first to review this car after renting it!';

  @override
  String carsFromAgency(String agencyName) {
    return 'Cars from $agencyName';
  }
}
