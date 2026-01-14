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
  String get manageFleet => 'Gérez Votre Flotte';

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
  String get rememberMe => 'Se souvenir de moi';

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
  String get rentalRequested => 'Demande de location';

  @override
  String get rentalApproved => 'Demande approuvée';

  @override
  String get rentalActivated => 'Location activée';

  @override
  String get rentalCompleted => 'Location terminée';

  @override
  String get rentalCancelled => 'Demande annulée';

  @override
  String get rentalModified => 'Demande modifiée';

  @override
  String get rentalRejected => 'Demande rejetée';

  @override
  String get rentalOverdue => 'Location en retard';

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
  String get noReviewsYet => 'Aucun avis pour le moment';

  @override
  String get beTheFirst =>
      'Soyez le premier à évaluer cette voiture après l\'avoir louée !';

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
  String get optional => 'Optionnel';

  @override
  String get agencyAddress => 'Adresse de l\'agence';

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

  @override
  String get carsAvailable => 'Voitures Disponibles';

  @override
  String get carsRented => 'Voitures Louées';

  @override
  String get carsReserved => 'Voitures Réservées';

  @override
  String get pendingApprovals => 'Approbations en attente';

  @override
  String get overdueRentals => 'Locations en retard';

  @override
  String get avgRating => 'Note Moyenne';

  @override
  String get reviewsCount => 'Nombre d\'avis';

  @override
  String get dzd => 'DZD';

  @override
  String get noRecentActivity => 'Aucune activité récente';

  @override
  String get errorLoadingStats => 'Erreur lors du chargement des stats';

  @override
  String ago(String time, String unit) {
    return 'il y a $time$unit';
  }

  @override
  String get minutesUnit => 'm';

  @override
  String get hoursUnit => 'h';

  @override
  String get actionRequested => 'Demandé';

  @override
  String get actionApproved => 'Approuvé';

  @override
  String get actionActivated => 'Activé';

  @override
  String get actionCompleted => 'Terminé';

  @override
  String get actionCancelled => 'Annulé';

  @override
  String get actionModified => 'Modifié';

  @override
  String get actionRejected => 'Rejeté';

  @override
  String get actionOverdue => 'En retard';

  @override
  String get add => 'Ajouter';

  @override
  String get addNewCar => 'Ajouter une nouvelle voiture';

  @override
  String get basicInformation => 'Informations de base';

  @override
  String get brand => 'Marque';

  @override
  String get model => 'Modèle';

  @override
  String get brandRequired => 'La marque est requise';

  @override
  String get modelRequired => 'Le modèle est requis';

  @override
  String get required => 'Requis';

  @override
  String get invalidYear => 'Année invalide';

  @override
  String get licensePlateRequired => 'La plaque d\'immatriculation est requise';

  @override
  String get categoryType => 'Catégorie et Type';

  @override
  String get bodyType => 'Type de carrosserie';

  @override
  String get invalid => 'Invalide';

  @override
  String get pricingDzd => 'Tarification (DZD)';

  @override
  String get oneDayPrice => 'Prix pour 1 jour';

  @override
  String get threeDaysPrice => 'Prix pour 3 jours (Optionnel)';

  @override
  String get sevenDaysPrice => 'Prix pour 7 jours (Optionnel)';

  @override
  String get leaveEmptyForBase =>
      'Laisser vide pour utiliser le prix d\'un jour';

  @override
  String get availability => 'Disponibilité';

  @override
  String get descriptionOptional => 'Description (Optionnel)';

  @override
  String get addDescriptionHint =>
      'Ajoutez des détails supplémentaires sur la voiture';

  @override
  String get images => 'Images';

  @override
  String get uploadImagesHint =>
      'Téléchargez jusqu\'à 10 images. La première image sera la couverture principale.';

  @override
  String get addImages => 'Ajouter des images';

  @override
  String get dailyCommute => 'Trajet quotidien';

  @override
  String get family => 'Famille';

  @override
  String get business => 'Affaires';

  @override
  String get adventureOffRoad => 'Aventure / Tout-terrain';

  @override
  String get vacation => 'Vacances';

  @override
  String get luxuryVip => 'Luxe / VIP';

  @override
  String get event => 'Événement';

  @override
  String get airportTransfer => 'Transfert aéroport';

  @override
  String get hatchback => 'Hatchback';

  @override
  String get coupe => 'Coupé';

  @override
  String get convertible => 'Cabriolet';

  @override
  String get minivan => 'Minifourgonnette';

  @override
  String get crossover => 'Crossover';

  @override
  String get pickup => 'Pickup';

  @override
  String get wagon => 'Break';

  @override
  String get jeep => 'Jeep';

  @override
  String get sport => 'Sport';

  @override
  String get microcar => 'Microcitadine';

  @override
  String get other => 'Autre';

  @override
  String get gasoline => 'Essence';

  @override
  String get color => 'Couleur';

  @override
  String get myFleet => 'Ma flotte';

  @override
  String get searchByBrandModel => 'Rechercher par marque ou modèle...';

  @override
  String get changeStatus => 'Changer le statut';

  @override
  String changeStatusFor(Object brand, Object model) {
    return 'Changer le statut pour $brand $model';
  }

  @override
  String deleteCarConfirm(Object brand, Object model) {
    return 'Êtes-vous sûr de vouloir supprimer $brand $model ?';
  }

  @override
  String statusChangedTo(Object status) {
    return 'Statut changé en $status';
  }

  @override
  String get noCarsFound => 'Aucune voiture trouvée';

  @override
  String get addFirstCar => 'Ajoutez votre première voiture pour commencer';

  @override
  String get errorLoadingCars => 'Erreur lors du chargement des voitures';

  @override
  String get searchRequestsHint =>
      'Rechercher par nom de voiture ou d\'utilisateur...';

  @override
  String get selectDateRange => 'Sélectionner la période';

  @override
  String get noRequestsFound => 'Aucune demande trouvée';

  @override
  String get tryAdjustFilters => 'Essayez d\'ajuster vos filtres';

  @override
  String get rejectionReason => 'Motif du rejet';

  @override
  String get approveRequest => 'Approuver la demande';

  @override
  String get rejectRequest => 'Rejeter la demande';

  @override
  String get completeRental => 'Terminer la location';

  @override
  String approveRequestConfirm(Object carName) {
    return 'Approuver la demande de location pour $carName ?\n\nLe statut de la voiture passera à \"Louée\".';
  }

  @override
  String get confirmAndRent => 'Confirmer et louer';

  @override
  String rejectRequestConfirm(Object carName) {
    return 'Rejeter la demande de location pour $carName ?';
  }

  @override
  String completeRentalConfirm(Object carName) {
    return 'Marquer la location comme terminée pour $carName ?\n\nLe statut de la voiture passera à \"Disponible\".';
  }

  @override
  String get fullName => 'Nom Complet';

  @override
  String get requestInformation => 'Informations sur la Demande';

  @override
  String get pricingSummary => 'Résumé de la Tarification';

  @override
  String get requestIdLabel => 'ID de Demande';

  @override
  String get created => 'Créé le';

  @override
  String get lastUpdated => 'Dernière Mise à jour';

  @override
  String get carName => 'Nom de la Voiture';

  @override
  String get licensePlate => 'Plaque d\'Immatriculation';

  @override
  String get failedToLoadRequest =>
      'Échec du chargement des détails de la demande';

  @override
  String get welcomeToRev => 'Bienvenue chez Rev Agency';

  @override
  String get loginToContinue =>
      'Connectez-vous pour continuer à gérer votre flotte';

  @override
  String get phoneNumber => 'Numéro de Téléphone';

  @override
  String get enterCurrentPassword => 'Entrez votre mot de passe actuel';

  @override
  String get enterNewPassword =>
      'Entrez votre nouveau mot de passe (min 6 caractères)';

  @override
  String get reenterNewPassword =>
      'Saisissez à nouveau votre nouveau mot de passe';

  @override
  String get rentalPrice => 'Prix de Location';

  @override
  String get description => 'Description';

  @override
  String get noDescription => 'Pas de description disponible.';

  @override
  String get carReviewed => 'Voiture évaluée';

  @override
  String reviewDetails(Object rating) {
    return 'Note: $rating/5';
  }
}
