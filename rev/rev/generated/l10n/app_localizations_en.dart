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
  String get willCalculateAutomatically => 'Will calculate automatically';

  @override
  String get confirm => 'Confirm';

  @override
  String get datePlaceholder => 'Select date';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get pickupLocation => 'Pickup Location';

  @override
  String get navHome => 'Home';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navRentals => 'My Rentals';

  @override
  String get navProfile => 'Profile';

  @override
  String get logoutTitle => 'Log Out';

  @override
  String get logoutMessage => 'Are you sure you want to log out?';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get logoutAction => 'Log Out';

  @override
  String get continueLabel => 'Continue';

  @override
  String get viewAction => 'View';

  @override
  String get findCarAction => 'Find a Car';

  @override
  String get screenRentalsTitle => 'My rentals';

  @override
  String get noRentalsMessage => 'No rentals yet';

  @override
  String get startTripMessage => 'Start your first trip now!';

  @override
  String get statusActive => 'Active';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Canceled';

  @override
  String get pickupLabel => 'Pick-up';

  @override
  String get returnLabel => 'Return';

  @override
  String get totalLabel => 'Total';

  @override
  String get screenFavoritesTitle => 'My favorites';

  @override
  String get selectPickupLocation => 'Select Pickup Location';

  @override
  String get selectReturnLocation => 'Select Return Location';

  @override
  String get returnDate => 'Return Date';

  @override
  String durationDays(int days) {
    return '$days Days';
  }

  @override
  String get searchEmptyMessage => 'Try adjusting your search or filters';

  @override
  String get signUpAction => 'Sign Up';

  @override
  String get logInAction => 'Log In';

  @override
  String get signUpTitle => 'Sign Up';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHelperText => 'Enter your email address';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get firstNameHelperText =>
      'Enter your first name as it appears in your driver\'s licence';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get creatingAccount => 'Creating…';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get searchCarsTitle => 'Search Cars';

  @override
  String get failedToLoadCars => 'Failed to load cars';

  @override
  String get retryAction => 'Retry';

  @override
  String get noCarsFound => 'No cars found';

  @override
  String get noCarsAvailable => 'No cars available';

  @override
  String get loginTitle => 'Log in';

  @override
  String get passwordLabelLogin => 'Password';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signInAction => 'Sign in';

  @override
  String get createAccountButton => 'Create an account';
}
