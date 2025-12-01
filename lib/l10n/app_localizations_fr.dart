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
}
