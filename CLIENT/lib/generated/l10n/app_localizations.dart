import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// The application title
  ///
  /// In en, this message translates to:
  /// **'REV'**
  String get appTitle;

  /// Welcome screen title
  ///
  /// In en, this message translates to:
  /// **'Find Your Drive'**
  String get findYourDrive;

  /// Sign up button text
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// Log in button text
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// Remember me checkbox label
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// Delete button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// View button text
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// Modify button text
  ///
  /// In en, this message translates to:
  /// **'Modify'**
  String get modify;

  /// Pickup location selector label
  ///
  /// In en, this message translates to:
  /// **'Select Pickup Location'**
  String get selectPickupLocation;

  /// Return location selector label
  ///
  /// In en, this message translates to:
  /// **'Select Return Location'**
  String get selectReturnLocation;

  /// Success message for rental confirmation
  ///
  /// In en, this message translates to:
  /// **'Rental confirmed successfully'**
  String get rentalConfirmedSuccessfully;

  /// Rental details section title
  ///
  /// In en, this message translates to:
  /// **'Rental Details'**
  String get rentalDetails;

  /// Pickup date label
  ///
  /// In en, this message translates to:
  /// **'Pickup Date'**
  String get pickupDate;

  /// Return date label
  ///
  /// In en, this message translates to:
  /// **'Return Date'**
  String get returnDate;

  /// Duration in days
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String durationDays(int count);

  /// Info text about price update
  ///
  /// In en, this message translates to:
  /// **'Price will update based on duration'**
  String get durationPriceUpdateInfo;

  /// Pickup location label
  ///
  /// In en, this message translates to:
  /// **'Pickup Location'**
  String get pickupLocation;

  /// Return location label
  ///
  /// In en, this message translates to:
  /// **'Return Location'**
  String get returnLocation;

  /// Price summary section title
  ///
  /// In en, this message translates to:
  /// **'Price Summary'**
  String get priceSummary;

  /// Base rate per day label
  ///
  /// In en, this message translates to:
  /// **'Base Rate Per Day'**
  String get baseRatePerDay;

  /// Number of days label
  ///
  /// In en, this message translates to:
  /// **'Number of Days'**
  String get numberOfDays;

  /// Subtotal label
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// Taxes and fees label
  ///
  /// In en, this message translates to:
  /// **'Taxes and Fees'**
  String get taxesAndFees;

  /// Total price label
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get totalPrice;

  /// Auto calculation info text
  ///
  /// In en, this message translates to:
  /// **'Will calculate automatically'**
  String get willCalculateAutomatically;

  /// Confirm button text
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Date picker placeholder
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get datePlaceholder;

  /// Location selector placeholder
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Confirm password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// First name field label
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// Login in progress text
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// Sign in button text
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// Hint for email/first name field
  ///
  /// In en, this message translates to:
  /// **'Enter your first name as it appears in your driver\'s licence'**
  String get emailDriversLicenseHint;

  /// Hint for last name field
  ///
  /// In en, this message translates to:
  /// **'Enter your last name as it appears in your driver\'s licence'**
  String get lastNameDriversLicenseHint;

  /// Profile screen title
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Message when user data is not available
  ///
  /// In en, this message translates to:
  /// **'No user data available'**
  String get noUserDataAvailable;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Save button text
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Name label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Email address label
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// Statistics section title
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// Total statistics label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Rentals label
  ///
  /// In en, this message translates to:
  /// **'Rentals'**
  String get rentals;

  /// Active status label
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// Ongoing status label
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get ongoing;

  /// Cancelled status label
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// Late status label
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// Overdue status label
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// Theme section title
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// Light theme description
  ///
  /// In en, this message translates to:
  /// **'Light background'**
  String get lightBackground;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// Dark theme description
  ///
  /// In en, this message translates to:
  /// **'Dark background'**
  String get darkBackground;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// System theme description
  ///
  /// In en, this message translates to:
  /// **'Follow system setting'**
  String get followSystemSetting;

  /// Language section title
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Change password section title
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Current password field label
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// Success message for password change
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChangedSuccessfully;

  /// Log out button text
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get areYouSureLogout;

  /// Filters section title
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// Brand filter label
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// Model filter label
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// Year range filter label
  ///
  /// In en, this message translates to:
  /// **'Year Range'**
  String get yearRange;

  /// Fuel type filter label
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get fuelType;

  /// Seats range filter label
  ///
  /// In en, this message translates to:
  /// **'Seats Range'**
  String get seatsRange;

  /// Seats attribute label
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// Price per day filter label
  ///
  /// In en, this message translates to:
  /// **'Price per Day (DA)'**
  String get pricePerDay;

  /// Currency unit (Algerian Dinar)
  ///
  /// In en, this message translates to:
  /// **'DZD'**
  String get da;

  /// Category filter label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Clear all filters button text
  ///
  /// In en, this message translates to:
  /// **'Clear All Filters'**
  String get clearAllFilters;

  /// Home navigation label
  ///
  /// In en, this message translates to:
  /// **'home'**
  String get home;

  /// Favorites navigation label
  ///
  /// In en, this message translates to:
  /// **'favorite'**
  String get favorite;

  /// My rentals navigation label
  ///
  /// In en, this message translates to:
  /// **'Rentals'**
  String get myRentals;

  /// No user data message
  ///
  /// In en, this message translates to:
  /// **'No user data available'**
  String get noUserData;

  /// Password changed success message
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChangedSuccess;

  /// Confirm password validation message
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// Confirm new password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// French language option
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Failed to load cars error message
  ///
  /// In en, this message translates to:
  /// **'Failed to load cars'**
  String get failedToLoadCars;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Optional helper text
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// Creating account progress text
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get creatingAccount;

  /// Create account button text
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// Notifications screen title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Mark all notifications as read
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// Empty notifications message
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// Empty notifications subtitle
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!'**
  String get youreAllCaughtUp;

  /// Mark single notification as read
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get markRead;

  /// Delete notification dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Notification'**
  String get deleteNotificationTitle;

  /// Delete notification dialog content
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this notification?'**
  String get deleteNotificationConfirm;

  /// Clear all notifications dialog title
  ///
  /// In en, this message translates to:
  /// **'Clear All Notifications'**
  String get clearAllNotificationsTitle;

  /// Clear all notifications dialog content
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all notifications?'**
  String get clearAllNotificationsConfirm;

  /// No cars found message
  ///
  /// In en, this message translates to:
  /// **'No cars found'**
  String get noCarsFound;

  /// Search cars hint text
  ///
  /// In en, this message translates to:
  /// **'Search cars...'**
  String get searchCarsHint;

  /// Brand filter label
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get filterBrand;

  /// Model filter label
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get filterModel;

  /// Fuel type filter label
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get filterFuelType;

  /// Category filter label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No cars available message
  ///
  /// In en, this message translates to:
  /// **'No cars available'**
  String get noCarsAvailable;

  /// No car data available message
  ///
  /// In en, this message translates to:
  /// **'No car data available'**
  String get noCarData;

  /// Taxes and fees included message
  ///
  /// In en, this message translates to:
  /// **'Taxes and fees included'**
  String get taxesFeesIncluded;

  /// Rental provider label
  ///
  /// In en, this message translates to:
  /// **'Rental Provider'**
  String get rentalProvider;

  /// Reviews label
  ///
  /// In en, this message translates to:
  /// **'reviews'**
  String get reviews;

  /// No description available message
  ///
  /// In en, this message translates to:
  /// **'No description available'**
  String get noDescription;

  /// No rentals yet message
  ///
  /// In en, this message translates to:
  /// **'No rentals yet'**
  String get noRentalsYet;

  /// Rental deleted success message
  ///
  /// In en, this message translates to:
  /// **'Rental deleted successfully'**
  String get rentalDeletedSuccess;

  /// Delete rental dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Rental?'**
  String get deleteRental;

  /// Delete rental confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this rental? This action cannot be undone.'**
  String get areYouSureDeleteRental;

  /// Rental deleted success message
  ///
  /// In en, this message translates to:
  /// **'Rental deleted successfully'**
  String get rentalDeletedSuccessfully;

  /// Modify rental coming soon message
  ///
  /// In en, this message translates to:
  /// **'Modify rental feature coming soon'**
  String get modifyRentalComingSoon;

  /// My favorites screen title
  ///
  /// In en, this message translates to:
  /// **'My Favorites'**
  String get myFavorites;

  /// No favorites yet message
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// Hint text for adding cars to favorites
  ///
  /// In en, this message translates to:
  /// **'Add cars to favorites from car details'**
  String get addCarsToFavorites;

  /// Home search bar hint text
  ///
  /// In en, this message translates to:
  /// **'search anywhere'**
  String get searchAnywhere;

  /// Search cars screen title
  ///
  /// In en, this message translates to:
  /// **'Search Cars'**
  String get searchCars;

  /// Algerian Dinar currency code
  ///
  /// In en, this message translates to:
  /// **'DZD'**
  String get dzd;

  /// For preposition
  ///
  /// In en, this message translates to:
  /// **'for'**
  String get forText;

  /// Day (singular) for pricing
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// Days (plural) for pricing
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// Select prefix for dropdowns
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Change button text
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// Changing in progress text
  ///
  /// In en, this message translates to:
  /// **'Changing...'**
  String get changing;

  /// Log out dialog title
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOutTitle;

  /// Log out confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logOutConfirmation;

  /// Image not available message
  ///
  /// In en, this message translates to:
  /// **'Image not available'**
  String get imageNotAvailable;

  /// Added to favorites message
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get addedToFavorites;

  /// Removed from favorites message
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// Description label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// Transmission attribute label
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get transmission;

  /// Year attribute label
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// Fuel type attribute label
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get fuelTypeAttr;

  /// Doors attribute label
  ///
  /// In en, this message translates to:
  /// **'Doors'**
  String get doors;

  /// Not available abbreviation
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// Rental updated successfully message
  ///
  /// In en, this message translates to:
  /// **'Rental updated successfully'**
  String get rentalUpdatedSuccessfully;

  /// Edit button text
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Rental period label
  ///
  /// In en, this message translates to:
  /// **'Rental Period'**
  String get rentalPeriod;

  /// Start date label
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// End date label
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// Locations section label
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// Dropoff location label
  ///
  /// In en, this message translates to:
  /// **'Dropoff Location'**
  String get dropoffLocation;

  /// Pricing section label
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// Last name label
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// Phone label
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// License label
  ///
  /// In en, this message translates to:
  /// **'License Number'**
  String get license;

  /// Edit profile button label
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Agency label
  ///
  /// In en, this message translates to:
  /// **'Agency'**
  String get agency;

  /// Body type label
  ///
  /// In en, this message translates to:
  /// **'Body Type'**
  String get bodyType;

  /// Color label
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// Leave a review button
  ///
  /// In en, this message translates to:
  /// **'Leave a Review'**
  String get leaveReview;

  /// Edit review button
  ///
  /// In en, this message translates to:
  /// **'Edit Review'**
  String get editReview;

  /// Review dialog title
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get reviewTitle;

  /// Rating label
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// Review comment field label
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get reviewComment;

  /// Submit review button
  ///
  /// In en, this message translates to:
  /// **'Submit Review'**
  String get submitReview;

  /// Review submission success message
  ///
  /// In en, this message translates to:
  /// **'Review submitted successfully'**
  String get reviewSubmitted;

  /// Rating validation message
  ///
  /// In en, this message translates to:
  /// **'Please select a rating'**
  String get pleaseSelectRating;

  /// Title for reviews section
  ///
  /// In en, this message translates to:
  /// **'Customer Reviews'**
  String get customerReviews;

  /// Message when there are no reviews
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// Message encouraging first review
  ///
  /// In en, this message translates to:
  /// **'Be the first to review this car after renting it!'**
  String get beTheFirst;

  /// Title showing filtered cars by agency
  ///
  /// In en, this message translates to:
  /// **'Cars from {agencyName}'**
  String carsFromAgency(String agencyName);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
