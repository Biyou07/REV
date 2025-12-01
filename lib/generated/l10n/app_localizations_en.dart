import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get apptitle => 'REV';

  @override
  String get myFavorites => 'My favorites';

  @override
  String get noFavouritesYet => 'No favourites yet';

  @override
  String get favouritesRefreshed => 'Favourites refreshed';

  @override
  String removedFromFavourites(String carTitle) {
    return '$carTitle removed from favourites';
  }

  @override
  String get undo => 'UNDO';

  @override
  String get search => 'search';

  @override
  String get home => 'home';

  @override
  String get myRentals => 'My rentals';

  @override
  String get profile => 'profile';

  @override
  String priceForDays(String price, int days) {
    return '$price DA for ${days}days';
  }

  @override
  String get rentalDetails => 'Rental details';

  @override
  String get pickupDate => 'Pickup Date';

  @override
  String get returnDate => 'Return Date';

  @override
  String durationDays(int days) {
    return 'Duration : $days days';
  }

  @override
  String get durationPriceUpdateInfo =>
      'Duration and price will update when dates are selected';

  @override
  String get pickupLocation => 'Pickup location';

  @override
  String get returnLocation => 'Return location';

  @override
  String get selectLocation => 'select location';

  @override
  String get priceSummary => 'Price summary';

  @override
  String get baseRatePerDay => 'Base rate per day';

  @override
  String get numberOfDays => 'Number of days';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get taxesAndFees => 'Taxes & fees (12%)';

  @override
  String get totalPrice => 'TOTAL PRICE :';

  @override
  String get willCalculateAutomatically => 'Will calculate automatically';

  @override
  String get confirm => 'Confirm';

  @override
  String get selectPickupLocation => 'Select Pickup Location';

  @override
  String get selectReturnLocation => 'Select Return Location';

  @override
  String get rentalConfirmedSuccessfully => 'Rental confirmed successfully!';

  @override
  String get datePlaceholder => 'mm/dd/yyyy';

  @override
  String get logIn => 'Log in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get invalidEmailOrPassword => 'Invalid email or password';

  @override
  String get createAccount => 'Create account';

  @override
  String get fullName => 'Full name';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get creating => 'Creating…';

  @override
  String get welcome => 'Welcome!';

  @override
  String get logOut => 'Log out';

  @override
  String get maxSpeed => 'Max Speed';

  @override
  String get seatingCapacity => 'Seating Capacity';

  @override
  String get fuel => 'Fuel';

  @override
  String get airConditioned => 'Air Conditioned';

  @override
  String get yes => 'Yes';

  @override
  String get rentalProvider => 'rental provider';

  @override
  String get views => '12K views';

  @override
  String get description => 'Description';

  @override
  String get carDescription =>
      'A modern and comfortable sedan equipped with air conditioning and a smooth automatic transmission. Perfect for city drives or long trips across Algeria. Reliable performance and excellent fuel efficiency make it ideal for daily rentals.';

  @override
  String get taxesAndFeesIncluded => 'Taxes and fees included';

  @override
  String get continueButton => 'Continue';

  @override
  String get navigateToBookingFlow => 'Navigate to BookingFlowScreen';

  @override
  String get noRentalsYet => 'No rentals yet';

  @override
  String get view => 'View';

  @override
  String get modify => 'Modify';

  @override
  String get modifyRentalComingSoon => 'Modify rental feature coming soon';

  @override
  String get deleteRental => 'Delete Rental?';

  @override
  String get deleteRentalConfirmation =>
      'Are you sure you want to delete this rental? This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get rentalDeletedSuccessfully => 'Rental deleted successfully';

  @override
  String get findYourDrive => 'Find your Drive';

  @override
  String get signUp => 'Sign up';
}
