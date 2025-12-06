// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'REV Car Rental';

  @override
  String get welcome => 'Find your Drive';

  @override
  String get signUp => 'Sign up';

  @override
  String get logIn => 'Log in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get myRentals => 'My rentals';

  @override
  String get myFavorites => 'My favorites';

  @override
  String get carDetails => 'Car Details';

  @override
  String get continueButton => 'Continue';

  @override
  String get searchAnywhere => 'search anywhere';

  @override
  String get noRentalsYet => 'No rentals yet';

  @override
  String get noFavoritesYet => 'No favourites yet';

  @override
  String get view => 'View';

  @override
  String get modify => 'Modify';

  @override
  String get delete => 'Delete';

  @override
  String get favouritesRefreshed => 'Favourites refreshed';

  @override
  String get undo => 'Undo';

  @override
  String get findYourDrive => 'Find your Drive';

  @override
  String get selectPickupLocation => 'Select pickup location';

  @override
  String get selectReturnLocation => 'Select return location';

  @override
  String get rentalConfirmedSuccessfully => 'Rental confirmed successfully';

  @override
  String get rentalDetails => 'Rental Details';

  @override
  String get pickupDate => 'Pickup Date';

  @override
  String get returnDate => 'Return Date';

  @override
  String get durationPriceUpdateInfo =>
      'Price will be updated based on duration';

  @override
  String get pickupLocation => 'Pickup Location';

  @override
  String get returnLocation => 'Return Location';

  @override
  String get priceSummary => 'Price Summary';

  @override
  String get baseRatePerDay => 'Base rate per day';

  @override
  String get numberOfDays => 'Number of days';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get taxesAndFees => 'Taxes and fees';

  @override
  String get totalPrice => 'Total Price';

  @override
  String get willCalculateAutomatically => 'Will calculate automatically';

  @override
  String get confirm => 'Confirm';

  @override
  String get datePlaceholder => 'Select date';

  @override
  String get selectLocation => 'Select location';

  @override
  String removedFromFavourites(Object carTitle) {
    return 'Removed $carTitle from favourites';
  }

  @override
  String priceForDays(Object days, Object price) {
    return 'Price for $days days: $price';
  }

  @override
  String durationDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }
}
