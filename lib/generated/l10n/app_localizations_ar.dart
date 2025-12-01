import 'app_localizations.dart';

class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get apptitle => 'REV';

  @override
  String get myFavorites => 'مفضلاتي';

  @override
  String get noFavouritesYet => 'لا توجد مفضلات بعد';

  @override
  String get favouritesRefreshed => 'تم تحديث المفضلات';

  @override
  String removedFromFavourites(String carTitle) {
    return 'تمت إزالة $carTitle من المفضلات';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get search => 'بحث';

  @override
  String get home => 'الرئيسية';

  @override
  String get myRentals => 'تأجيراتي';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String priceForDays(String price, int days) {
    return '$price دج لمدة $days أيام';
  }

  @override
  String get rentalDetails => 'تفاصيل التأجير';

  @override
  String get pickupDate => 'تاريخ الاستلام';

  @override
  String get returnDate => 'تاريخ الإرجاع';

  @override
  String durationDays(int days) {
    return 'المدة : $days أيام';
  }

  @override
  String get durationPriceUpdateInfo =>
      'ستتم تحديث المدة والسعر عند اختيار التواريخ';

  @override
  String get pickupLocation => 'موقع الاستلام';

  @override
  String get returnLocation => 'موقع الإرجاع';

  @override
  String get selectLocation => 'اختر الموقع';

  @override
  String get priceSummary => 'ملخص السعر';

  @override
  String get baseRatePerDay => 'السعر الأساسي لكل يوم';

  @override
  String get numberOfDays => 'عدد الأيام';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get taxesAndFees => 'الضرائب والرسوم (12%)';

  @override
  String get totalPrice => 'السعر الإجمالي :';

  @override
  String get willCalculateAutomatically => 'سيتم الحساب تلقائياً';

  @override
  String get confirm => 'تأكيد';

  @override
  String get selectPickupLocation => 'اختر موقع الاستلام';

  @override
  String get selectReturnLocation => 'اختر موقع الإرجاع';

  @override
  String get rentalConfirmedSuccessfully => 'تم تأكيد التأجير بنجاح!';

  @override
  String get datePlaceholder => 'شهر/يوم/سنة';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signingIn => 'جاري تسجيل الدخول…';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get createAnAccount => 'إنشاء حساب';

  @override
  String get invalidEmailOrPassword =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get creating => 'جاري الإنشاء…';

  @override
  String get welcome => 'مرحباً!';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get maxSpeed => 'السرعة القصوى';

  @override
  String get seatingCapacity => 'سعة المقاعد';

  @override
  String get fuel => 'الوقود';

  @override
  String get airConditioned => 'مكيف';

  @override
  String get yes => 'نعم';

  @override
  String get rentalProvider => 'مزود التأجير';

  @override
  String get views => '12 ألف مشاهدة';

  @override
  String get description => 'الوصف';

  @override
  String get carDescription =>
      'سيارة سيدان حديثة ومريحة مجهزة بتكييف هواء وناقل حركة أوتوماتيكي سلس. مثالية للقيادة في المدينة أو الرحلات الطويلة عبر الجزائر. أداء موثوق وكفاءة وقود ممتازة تجعلها مثالية للتأجير اليومي.';

  @override
  String get taxesAndFeesIncluded => 'شامل الضرائب والرسوم';

  @override
  String get continueButton => 'متابعة';

  @override
  String get navigateToBookingFlow => 'الانتقال إلى شاشة حجز';

  @override
  String get noRentalsYet => 'لا توجد تأجيرات بعد';

  @override
  String get view => 'عرض';

  @override
  String get modify => 'تعديل';

  @override
  String get modifyRentalComingSoon => 'ميزة تعديل التأجير قريباً';

  @override
  String get deleteRental => 'حذف التأجير؟';

  @override
  String get deleteRentalConfirmation =>
      'هل أنت متأكد من حذف هذا التأجير؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get rentalDeletedSuccessfully => 'تم حذف التأجير بنجاح';

  @override
  String get findYourDrive => 'ابحث عن رحلتك';

  @override
  String get signUp => 'إنشاء حساب';
}
