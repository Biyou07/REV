// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ريف - تأجير السيارات';

  @override
  String get welcome => 'اعثر على سيارتك';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get myRentals => 'إيجاراتي';

  @override
  String get myFavorites => 'المفضلة';

  @override
  String get carDetails => 'تفاصيل السيارة';

  @override
  String get continueButton => 'متابعة';

  @override
  String get searchAnywhere => 'ابحث في أي مكان';

  @override
  String get noRentalsYet => 'لا توجد إيجارات بعد';

  @override
  String get noFavoritesYet => 'لا توجد مفضلات بعد';

  @override
  String get view => 'عرض';

  @override
  String get modify => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get favouritesRefreshed => 'تم تحديث المفضلات';

  @override
  String get undo => 'تراجع';

  @override
  String get findYourDrive => 'اعثر على قيادتك';

  @override
  String get selectPickupLocation => 'اختر موقع الاستلام';

  @override
  String get selectReturnLocation => 'اختر موقع الإرجاع';

  @override
  String get rentalConfirmedSuccessfully => 'تم تأكيد التأجير بنجاح';

  @override
  String get rentalDetails => 'تفاصيل التأجير';

  @override
  String get pickupDate => 'تاريخ الاستلام';

  @override
  String get returnDate => 'تاريخ الإرجاع';

  @override
  String get durationPriceUpdateInfo => 'سيتم تحديث السعر بناءً على المدة';

  @override
  String get pickupLocation => 'موقع الاستلام';

  @override
  String get returnLocation => 'موقع الإرجاع';

  @override
  String get priceSummary => 'ملخص السعر';

  @override
  String get baseRatePerDay => 'السعر الأساسي لليوم';

  @override
  String get numberOfDays => 'عدد الأيام';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get taxesAndFees => 'الضرائب والرسوم';

  @override
  String get totalPrice => 'السعر الإجمالي';

  @override
  String get willCalculateAutomatically => 'سيتم الحساب تلقائياً';

  @override
  String get confirm => 'تأكيد';

  @override
  String get datePlaceholder => 'اختر التاريخ';

  @override
  String get selectLocation => 'اختر الموقع';

  @override
  String removedFromFavourites(Object carTitle) {
    return 'تم إزالة $carTitle من المفضلات';
  }

  @override
  String priceForDays(Object days, Object price) {
    return 'السعر لمدة $days أيام: $price';
  }

  @override
  String durationDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }
}
