// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Agence Rev';

  @override
  String get logIn => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get agencyName => 'Nom de l\'agence';

  @override
  String get phone => 'Téléphone';

  @override
  String get address => 'Adresse';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ?';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ?';

  @override
  String get signingIn => 'Connexion en cours...';

  @override
  String get creatingAccount => 'Création du compte...';

  @override
  String get loginSuccess => 'Connexion réussie';

  @override
  String get signupSuccess => 'Inscription réussie';

  @override
  String get agencyNameHint => 'ex. Atlas Rent Cars';

  @override
  String get agencyNameHelper => 'Ce nom sera visible pour les clients';

  @override
  String get emailHelper => 'Utilisez votre adresse e-mail professionnelle';

  @override
  String get cars => 'Voitures';

  @override
  String get carManagement => 'Gestion des voitures';

  @override
  String get addCar => 'Ajouter une voiture';

  @override
  String get editCar => 'Modifier la voiture';

  @override
  String get deleteCar => 'Supprimer la voiture';

  @override
  String get viewCar => 'Voir la voiture';

  @override
  String get searchCars => 'Rechercher des voitures...';

  @override
  String get allCars => 'Toutes les voitures';

  @override
  String carsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voitures trouvées',
      one: '1 voiture trouvée',
      zero: 'Aucune voiture trouvée',
    );
    return '$_temp0';
  }

  @override
  String get type => 'Type';

  @override
  String get status => 'Statut';

  @override
  String get available => 'Disponible';

  @override
  String get rented => 'Louée';

  @override
  String get maintenance => 'Maintenance';

  @override
  String get reserved => 'Réservée';

  @override
  String get notAvailable => 'Non disponible';

  @override
  String get carDetails => 'Détails de la voiture';

  @override
  String get specifications => 'Spécifications';

  @override
  String get pricing => 'Tarification';

  @override
  String get pricePerDay => 'Prix par jour';

  @override
  String get year => 'Année';

  @override
  String get seats => 'Sièges';

  @override
  String get passengers => 'Passagers';

  @override
  String get doors => 'Portes';

  @override
  String get transmission => 'Transmission';

  @override
  String get automatic => 'Automatique';

  @override
  String get manual => 'Manuelle';

  @override
  String get fuel => 'Carburant';

  @override
  String get fuelType => 'Type de carburant';

  @override
  String get petrol => 'Essence';

  @override
  String get diesel => 'Diesel';

  @override
  String get electric => 'Électrique';

  @override
  String get hybrid => 'Hybride';

  @override
  String get airConditioning => 'Climatisation';

  @override
  String get gps => 'GPS';

  @override
  String get sedan => 'Berline';

  @override
  String get suv => 'SUV';

  @override
  String get truck => 'Camion';

  @override
  String get van => 'Fourgonnette';

  @override
  String get carDeletedSuccess => 'Voiture supprimée avec succès';

  @override
  String get deleteCarConfirmation =>
      'Êtes-vous sûr de vouloir supprimer cette voiture ?';

  @override
  String get carAddedSuccess => 'Voiture ajoutée avec succès';

  @override
  String get carUpdatedSuccess => 'Voiture mise à jour avec succès';

  @override
  String get requests => 'Demandes';

  @override
  String get rentalRequests => 'Demandes de location';

  @override
  String get requestDetails => 'Détails de la demande';

  @override
  String get pending => 'En attente';

  @override
  String get approved => 'Approuvée';

  @override
  String get rejected => 'Rejetée';

  @override
  String get completed => 'Terminée';

  @override
  String get active => 'Active';

  @override
  String get cancelled => 'Annulée';

  @override
  String get approve => 'Approuver';

  @override
  String get reject => 'Rejeter';

  @override
  String get complete => 'Terminer';

  @override
  String get view => 'Voir';

  @override
  String get customerInfo => 'Informations client';

  @override
  String get customerName => 'Nom du client';

  @override
  String get rentalPeriod => 'Période de location';

  @override
  String get startDate => 'Date de début';

  @override
  String get endDate => 'Date de fin';

  @override
  String get duration => 'Durée';

  @override
  String get days => 'jours';

  @override
  String get totalPrice => 'Prix total';

  @override
  String get numberOfDays => 'Nombre de jours';

  @override
  String get locationDetails => 'Détails de l\'emplacement';

  @override
  String get pickupLocation => 'Lieu de prise en charge';

  @override
  String get returnLocation => 'Lieu de retour';

  @override
  String get rejectionReasonRequired => 'Veuillez fournir une raison de rejet';

  @override
  String requestsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes trouvées',
      one: '1 demande trouvée',
      zero: 'Aucune demande trouvée',
    );
    return '$_temp0';
  }

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get overview => 'Aperçu';

  @override
  String get totalCars => 'Total des voitures';

  @override
  String get totalRequests => 'Total des demandes';

  @override
  String get activeRentals => 'Locations actives';

  @override
  String get revenue => 'Revenu';

  @override
  String get recentActivity => 'Activité récente';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get agencyDetails => 'Détails de l\'agence';

  @override
  String get license => 'Licence';

  @override
  String get statistics => 'Statistiques';

  @override
  String get averageRating => 'Note moyenne';

  @override
  String get reviews => 'Avis';

  @override
  String get security => 'Sécurité';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get updatePassword => 'Mettre à jour le mot de passe';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get logOutTitle => 'Se déconnecter';

  @override
  String get logOutConfirmation =>
      'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get passwordChangedSuccess => 'Mot de passe modifié avec succès';

  @override
  String get passwordMinLength =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get failedToLoadProfile => 'Échec du chargement du profil';

  @override
  String get language => 'Langue';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'Arabe';

  @override
  String get theme => 'Thème';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get system => 'Système';

  @override
  String get lightBackground => 'Arrière-plan clair';

  @override
  String get darkBackground => 'Arrière-plan sombre';

  @override
  String get followSystemSetting => 'Suivre les paramètres du système';

  @override
  String get home => 'Accueil';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get confirm => 'Confirmer';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get loading => 'Chargement...';

  @override
  String get retry => 'Réessayer';

  @override
  String get refresh => 'Actualiser';

  @override
  String get search => 'Rechercher';

  @override
  String get filter => 'Filtrer';

  @override
  String get sort => 'Trier';

  @override
  String get noDataAvailable => 'Aucune donnée disponible';

  @override
  String get fieldRequired => 'Ce champ est requis';

  @override
  String get somethingWentWrong => 'Quelque chose s\'est mal passé';

  @override
  String get tryAgain => 'Réessayer';
}
