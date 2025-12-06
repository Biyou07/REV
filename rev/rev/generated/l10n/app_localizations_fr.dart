// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'REV';

  @override
  String get willCalculateAutomatically => 'Calculé automatiquement';

  @override
  String get confirm => 'Confirmer';

  @override
  String get datePlaceholder => 'Choisir une date';

  @override
  String get selectLocation => 'Choisir un lieu';

  @override
  String get pickupLocation => 'Lieu de retrait';

  @override
  String get navHome => 'Accueil';

  @override
  String get navFavorites => 'Favoris';

  @override
  String get navRentals => 'Mes locations';

  @override
  String get navProfile => 'Profil';

  @override
  String get logoutTitle => 'Déconnexion';

  @override
  String get logoutMessage => 'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get logoutAction => 'Se déconnecter';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get viewAction => 'Voir';

  @override
  String get findCarAction => 'Trouver une voiture';

  @override
  String get screenRentalsTitle => 'Mes locations';

  @override
  String get noRentalsMessage => 'Aucune location';

  @override
  String get startTripMessage => 'Commencez votre premier voyage !';

  @override
  String get statusActive => 'Actif';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get pickupLabel => 'Retrait';

  @override
  String get returnLabel => 'Retour';

  @override
  String get totalLabel => 'Total';

  @override
  String get screenFavoritesTitle => 'Mes favoris';

  @override
  String get selectPickupLocation => 'Lieu de retrait';

  @override
  String get selectReturnLocation => 'Lieu de retour';

  @override
  String get returnDate => 'Date de retour';

  @override
  String durationDays(int days) {
    return '$days Jours';
  }

  @override
  String get searchEmptyMessage => 'Essayez d\'ajuster votre recherche';

  @override
  String get signUpAction => 'S\'inscrire';

  @override
  String get logInAction => 'Se connecter';

  @override
  String get signUpTitle => 'S\'inscrire';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get emailHelperText => 'Entrez votre adresse e-mail';

  @override
  String get firstNameLabel => 'Prénom';

  @override
  String get firstNameHelperText =>
      'Entrez votre prénom tel qu\'il apparaît sur votre permis de conduire';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get creatingAccount => 'Création…';

  @override
  String get createAccountAction => 'Créer un compte';

  @override
  String get searchCarsTitle => 'Rechercher des voitures';

  @override
  String get failedToLoadCars => 'Échec du chargement des voitures';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get noCarsFound => 'Aucune voiture trouvée';

  @override
  String get noCarsAvailable => 'Aucune voiture disponible';

  @override
  String get loginTitle => 'Se connecter';

  @override
  String get passwordLabelLogin => 'Mot de passe';

  @override
  String get signingIn => 'Connexion…';

  @override
  String get signInAction => 'Se connecter';

  @override
  String get createAccountButton => 'Créer un compte';
}
