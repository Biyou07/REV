// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'REV';

  @override
  String get willCalculateAutomatically => 'سيتم الحساب تلقائياً';

  @override
  String get confirm => 'تأكيد';

  @override
  String get datePlaceholder => 'اختر التاريخ';

  @override
  String get selectLocation => 'اختر الموقع';

  @override
  String get pickupLocation => 'موقع الاستلام';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navFavorites => 'المفضلة';

  @override
  String get navRentals => 'حجوزاتي';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get logoutTitle => 'تسجيل الخروج';

  @override
  String get logoutMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get logoutAction => 'خروج';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get viewAction => 'عرض';

  @override
  String get findCarAction => 'ابحث عن سيارة';

  @override
  String get screenRentalsTitle => 'حجوزاتي';

  @override
  String get noRentalsMessage => 'لا توجد حجوزات بعد';

  @override
  String get startTripMessage => 'ابدأ رحلتك الأولى الآن!';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get pickupLabel => 'استلام';

  @override
  String get returnLabel => 'إرجاع';

  @override
  String get totalLabel => 'المجموع';

  @override
  String get screenFavoritesTitle => 'مفضلاتي';

  @override
  String get selectPickupLocation => 'اختر موقع الاستلام';

  @override
  String get selectReturnLocation => 'اختر موقع الإرجاع';

  @override
  String get returnDate => 'تاريخ الإرجاع';

  @override
  String durationDays(int days) {
    return '$days أيام';
  }

  @override
  String get searchEmptyMessage => 'حاول تعديل البحث أو الفلاتر';

  @override
  String get signUpAction => 'إنشاء حساب';

  @override
  String get logInAction => 'تسجيل الدخول';

  @override
  String get signUpTitle => 'إنشاء حساب';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHelperText => 'أدخل عنوان بريدك الإلكتروني';

  @override
  String get firstNameLabel => 'الاسم الأول';

  @override
  String get firstNameHelperText => 'أدخل اسمك الأول كما يظهر في رخصة القيادة';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get creatingAccount => 'جاري الإنشاء…';

  @override
  String get createAccountAction => 'إنشاء حساب';

  @override
  String get searchCarsTitle => 'البحث عن السيارات';

  @override
  String get failedToLoadCars => 'فشل تحميل السيارات';

  @override
  String get retryAction => 'إعادة المحاولة';

  @override
  String get noCarsFound => 'لم يتم العثور على سيارات';

  @override
  String get noCarsAvailable => 'لا توجد سيارات متاحة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get passwordLabelLogin => 'كلمة المرور';

  @override
  String get signingIn => 'جاري تسجيل الدخول…';

  @override
  String get signInAction => 'تسجيل الدخول';

  @override
  String get createAccountButton => 'إنشاء حساب';
}
