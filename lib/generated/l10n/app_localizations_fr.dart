import 'app_localizations.dart';

class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get apptitle => 'REV';

  @override
  String get myFavorites => 'Mes favoris';

  @override
  String get noFavouritesYet => 'Aucun favori pour le moment';

  @override
  String get favouritesRefreshed => 'Favoris actualisés';

  @override
  String removedFromFavourites(String carTitle) {
    return '$carTitle retiré des favoris';
  }

  @override
  String get undo => 'ANNULER';

  @override
  String get search => 'recherche';

  @override
  String get home => 'accueil';

  @override
  String get myRentals => 'Mes locations';

  @override
  String get profile => 'profil';

  @override
  String priceForDays(String price, int days) {
    return '$price DA pour ${days}jours';
  }

  @override
  String get rentalDetails => 'Détails de location';

  @override
  String get pickupDate => 'Date de prise en charge';

  @override
  String get returnDate => 'Date de retour';

  @override
  String durationDays(int days) {
    return 'Durée : $days jours';
  }

  @override
  String get durationPriceUpdateInfo =>
      'La durée et le prix seront mis à jour lorsque les dates seront sélectionnées';

  @override
  String get pickupLocation => 'Lieu de prise en charge';

  @override
  String get returnLocation => 'Lieu de retour';

  @override
  String get selectLocation => 'sélectionner un lieu';

  @override
  String get priceSummary => 'Résumé des prix';

  @override
  String get baseRatePerDay => 'Tarif de base par jour';

  @override
  String get numberOfDays => 'Nombre de jours';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get taxesAndFees => 'Taxes et frais (12%)';

  @override
  String get totalPrice => 'PRIX TOTAL :';

  @override
  String get willCalculateAutomatically => 'Sera calculé automatiquement';

  @override
  String get confirm => 'Confirmer';

  @override
  String get selectPickupLocation => 'Sélectionner le lieu de prise en charge';

  @override
  String get selectReturnLocation => 'Sélectionner le lieu de retour';

  @override
  String get rentalConfirmedSuccessfully => 'Location confirmée avec succès !';

  @override
  String get datePlaceholder => 'mm/jj/aaaa';

  @override
  String get logIn => 'Se connecter';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get signingIn => 'Connexion…';

  @override
  String get signIn => 'Se connecter';

  @override
  String get createAnAccount => 'Créer un compte';

  @override
  String get invalidEmailOrPassword => 'E-mail ou mot de passe invalide';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get fullName => 'Nom complet';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get creating => 'Création…';

  @override
  String get welcome => 'Bienvenue !';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get maxSpeed => 'Vitesse maximale';

  @override
  String get seatingCapacity => 'Capacité d\'accueil';

  @override
  String get fuel => 'Carburant';

  @override
  String get airConditioned => 'Climatisé';

  @override
  String get yes => 'Oui';

  @override
  String get rentalProvider => 'fournisseur de location';

  @override
  String get views => '12K vues';

  @override
  String get description => 'Description';

  @override
  String get carDescription =>
      'Une berline moderne et confortable équipée de la climatisation et d\'une transmission automatique fluide. Parfait pour les trajets en ville ou les longs voyages à travers l\'Algérie. Des performances fiables et une excellente efficacité énergétique en font un choix idéal pour les locations quotidiennes.';

  @override
  String get taxesAndFeesIncluded => 'Taxes et frais inclus';

  @override
  String get continueButton => 'Continuer';

  @override
  String get navigateToBookingFlow => 'Naviguer vers l\'écran de réservation';

  @override
  String get noRentalsYet => 'Aucune location pour le moment';

  @override
  String get view => 'Voir';

  @override
  String get modify => 'Modifier';

  @override
  String get modifyRentalComingSoon =>
      'Fonction de modification de location bientôt disponible';

  @override
  String get deleteRental => 'Supprimer la location ?';

  @override
  String get deleteRentalConfirmation =>
      'Êtes-vous sûr de vouloir supprimer cette location ? Cette action ne peut pas être annulée.';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get rentalDeletedSuccessfully => 'Location supprimée avec succès';

  @override
  String get findYourDrive => 'Trouvez votre conduite';

  @override
  String get signUp => 'S\'inscrire';
}
