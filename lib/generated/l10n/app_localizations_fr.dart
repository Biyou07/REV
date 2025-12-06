// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'REV Location de Voitures';

  @override
  String get welcome => 'Trouvez votre voiture';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get logIn => 'Se connecter';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get signIn => 'Se connecter';

  @override
  String get myRentals => 'Mes locations';

  @override
  String get myFavorites => 'Mes favoris';

  @override
  String get carDetails => 'Détails de la voiture';

  @override
  String get continueButton => 'Continuer';

  @override
  String get searchAnywhere => 'rechercher n\'importe où';

  @override
  String get noRentalsYet => 'Pas encore de locations';

  @override
  String get noFavoritesYet => 'Pas encore de favoris';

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
