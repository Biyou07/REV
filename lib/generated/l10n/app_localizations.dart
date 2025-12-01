import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';


abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();


  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];


  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  String get apptitle;
  String get myFavorites;
  String get noFavouritesYet;
  String get favouritesRefreshed;
  String removedFromFavourites(String carTitle);
  String get undo;
  String get search;
  String get home;
  String get myRentals;
  String get profile;
  String priceForDays(String price, int days);
  String get rentalDetails;
  String get pickupDate;
  String get returnDate;
  String durationDays(int days);
  String get durationPriceUpdateInfo;
  String get pickupLocation;
  String get returnLocation;
  String get selectLocation;
  String get priceSummary;
  String get baseRatePerDay;
  String get numberOfDays;
  String get subtotal;
  String get taxesAndFees;
  String get totalPrice;
  String get willCalculateAutomatically;
  String get confirm;
  String get selectPickupLocation;
  String get selectReturnLocation;
  String get rentalConfirmedSuccessfully;
  String get datePlaceholder;
  String get logIn;
  String get email;
  String get password;
  String get signingIn;
  String get signIn;
  String get createAnAccount;
  String get invalidEmailOrPassword;
  String get createAccount;
  String get fullName;
  String get confirmPassword;
  String get creating;
  String get welcome;
  String get logOut;
  String get maxSpeed;
  String get seatingCapacity;
  String get fuel;
  String get airConditioned;
  String get yes;
  String get rentalProvider;
  String get views;
  String get description;
  String get carDescription;
  String get taxesAndFeesIncluded;
  String get continueButton;
  String get navigateToBookingFlow;
  String get noRentalsYet;
  String get view;
  String get modify;
  String get modifyRentalComingSoon;
  String get deleteRental;
  String get deleteRentalConfirmation;
  String get cancel;
  String get delete;
  String get rentalDeletedSuccessfully;
  String get findYourDrive;
  String get signUp;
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
