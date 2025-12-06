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
}
