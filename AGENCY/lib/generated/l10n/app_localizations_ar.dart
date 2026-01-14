// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'وكالة ريف';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get signUp => 'التسجيل';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get agencyName => 'اسم الوكالة';

  @override
  String get phone => 'الهاتف';

  @override
  String get address => 'العنوان';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get manageFleet => 'إدارة أسطولك';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get alreadyHaveAccount => 'هل لديك حساب بالفعل؟';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get signingIn => 'جاري تسجيل الدخول...';

  @override
  String get creatingAccount => 'جاري إنشاء الحساب...';

  @override
  String get loginSuccess => 'تم تسجيل الدخول بنجاح';

  @override
  String get signupSuccess => 'تم التسجيل بنجاح';

  @override
  String get agencyNameHint => 'مثال: أطلس لتأجير السيارات';

  @override
  String get agencyNameHelper => 'سيكون هذا الاسم مرئيًا للعملاء';

  @override
  String get emailHelper => 'استخدم بريد عملك الإلكتروني';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get cars => 'السيارات';

  @override
  String get carManagement => 'إدارة السيارات';

  @override
  String get addCar => 'إضافة سيارة';

  @override
  String get editCar => 'تعديل السيارة';

  @override
  String get deleteCar => 'حذف السيارة';

  @override
  String get viewCar => 'عرض السيارة';

  @override
  String get searchCars => 'البحث عن سيارات...';

  @override
  String get allCars => 'كل السيارات';

  @override
  String carsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count سيارات',
      one: 'تم العثور على سيارة واحدة',
      zero: 'لم يتم العثور على سيارات',
    );
    return '$_temp0';
  }

  @override
  String get type => 'النوع';

  @override
  String get status => 'الحالة';

  @override
  String get available => 'متاحة';

  @override
  String get rented => 'مؤجرة';

  @override
  String get maintenance => 'صيانة';

  @override
  String get reserved => 'محجوزة';

  @override
  String get notAvailable => 'غير متاحة';

  @override
  String get carDetails => 'تفاصيل السيارة';

  @override
  String get specifications => 'المواصفات';

  @override
  String get pricing => 'التسعير';

  @override
  String get pricePerDay => 'السعر لليوم';

  @override
  String get year => 'السنة';

  @override
  String get seats => 'المقاعد';

  @override
  String get passengers => 'الركاب';

  @override
  String get doors => 'الأبواب';

  @override
  String get transmission => 'ناقل الحركة';

  @override
  String get automatic => 'أوتوماتيك';

  @override
  String get manual => 'يدوي';

  @override
  String get fuel => 'الوقود';

  @override
  String get fuelType => 'نوع الوقود';

  @override
  String get petrol => 'بنزين';

  @override
  String get diesel => 'ديزل';

  @override
  String get electric => 'كهربائي';

  @override
  String get hybrid => 'هجين';

  @override
  String get airConditioning => 'تكييف الهواء';

  @override
  String get gps => 'نظام تحديد المواقع';

  @override
  String get sedan => 'سيدان';

  @override
  String get suv => 'دفع رباعي';

  @override
  String get truck => 'شاحنة';

  @override
  String get van => 'فان';

  @override
  String get carDeletedSuccess => 'تم حذف السيارة بنجاح';

  @override
  String get deleteCarConfirmation => 'هل أنت متأكد من حذف هذه السيارة؟';

  @override
  String get carAddedSuccess => 'تمت إضافة السيارة بنجاح';

  @override
  String get carUpdatedSuccess => 'تم تحديث السيارة بنجاح';

  @override
  String get requests => 'الطلبات';

  @override
  String get rentalRequests => 'طلبات التأجير';

  @override
  String get requestDetails => 'تفاصيل الطلب';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get approved => 'موافق عليه';

  @override
  String get rejected => 'مرفوض';

  @override
  String get completed => 'مكتمل';

  @override
  String get active => 'نشط';

  @override
  String get cancelled => 'ملغى';

  @override
  String get approve => 'موافقة';

  @override
  String get reject => 'رفض';

  @override
  String get complete => 'إكمال';

  @override
  String get view => 'عرض';

  @override
  String get customerInfo => 'معلومات العميل';

  @override
  String get customerName => 'اسم العميل';

  @override
  String get rentalPeriod => 'فترة التأجير';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get duration => 'المدة';

  @override
  String get days => 'أيام';

  @override
  String get totalPrice => 'السعر الإجمالي';

  @override
  String get numberOfDays => 'عدد الأيام';

  @override
  String get locationDetails => 'تفاصيل الموقع';

  @override
  String get pickupLocation => 'موقع الاستلام';

  @override
  String get returnLocation => 'موقع الإرجاع';

  @override
  String get rejectionReasonRequired => 'يرجى تقديم سبب الرفض';

  @override
  String requestsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count طلبات',
      one: 'تم العثور على طلب واحد',
      zero: 'لم يتم العثور على طلبات',
    );
    return '$_temp0';
  }

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get totalCars => 'إجمالي السيارات';

  @override
  String get totalRequests => 'إجمالي الطلبات';

  @override
  String get activeRentals => 'التأجيرات النشطة';

  @override
  String get revenue => 'الإيرادات';

  @override
  String get recentActivity => 'النشاط الأخير';

  @override
  String get rentalRequested => 'طلب تأجير جديد';

  @override
  String get rentalApproved => 'تمت الموافقة على الطلب';

  @override
  String get rentalActivated => 'بدأ التأجير';

  @override
  String get rentalCompleted => 'تم إنهاء التأجير';

  @override
  String get rentalCancelled => 'تم إلغاء الطلب';

  @override
  String get rentalModified => 'تم تعديل الطلب';

  @override
  String get rentalRejected => 'تم رفض الطلب';

  @override
  String get rentalOverdue => 'تأجير متأخر';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get agencyDetails => 'تفاصيل الوكالة';

  @override
  String get license => 'الترخيص';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get averageRating => 'متوسط التقييم';

  @override
  String get reviews => 'التقييمات';

  @override
  String get noReviewsYet => 'لا توجد تقييمات بعد';

  @override
  String get beTheFirst => 'كن أول من يقيم هذه السيارة بعد استئجارها!';

  @override
  String get security => 'الأمان';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get logOutTitle => 'تسجيل الخروج';

  @override
  String get logOutConfirmation => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get passwordChangedSuccess => 'تم تغيير كلمة المرور بنجاح';

  @override
  String get passwordMinLength =>
      'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمات المرور غير متطابقة';

  @override
  String get failedToLoadProfile => 'فشل تحميل الملف الشخصي';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get french => 'الفرنسية';

  @override
  String get arabic => 'العربية';

  @override
  String get theme => 'المظهر';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get system => 'النظام';

  @override
  String get lightBackground => 'خلفية فاتحة';

  @override
  String get darkBackground => 'خلفية داكنة';

  @override
  String get followSystemSetting => 'اتبع إعدادات النظام';

  @override
  String get home => 'الرئيسية';

  @override
  String get optional => 'اختياري';

  @override
  String get agencyAddress => 'عنوان الوكالة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get confirm => 'تأكيد';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get ok => 'موافق';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get refresh => 'تحديث';

  @override
  String get search => 'بحث';

  @override
  String get filter => 'تصفية';

  @override
  String get sort => 'ترتيب';

  @override
  String get noDataAvailable => 'لا توجد بيانات متاحة';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get carsAvailable => 'السيارات المتاحة';

  @override
  String get carsRented => 'السيارات المؤجرة';

  @override
  String get carsReserved => 'السيارات المحجوزة';

  @override
  String get pendingApprovals => 'طلبات في انتظار الموافقة';

  @override
  String get overdueRentals => 'إيجارات متأخرة';

  @override
  String get avgRating => 'متوسط التقييم';

  @override
  String get reviewsCount => 'عدد التقييمات';

  @override
  String get dzd => 'د.ج';

  @override
  String get noRecentActivity => 'لا يوجد نشاط أخير';

  @override
  String get errorLoadingStats => 'خطأ في تحميل الإحصائيات';

  @override
  String ago(String time, String unit) {
    return 'قبل $time$unit';
  }

  @override
  String get minutesUnit => 'د';

  @override
  String get hoursUnit => 'سا';

  @override
  String get actionRequested => 'مطلوب';

  @override
  String get actionApproved => 'موافق عليه';

  @override
  String get actionActivated => 'نشط';

  @override
  String get actionCompleted => 'مكتمل';

  @override
  String get actionCancelled => 'ملغى';

  @override
  String get actionModified => 'معدل';

  @override
  String get actionRejected => 'مرفوض';

  @override
  String get actionOverdue => 'متأخر';

  @override
  String get add => 'إضافة';

  @override
  String get addNewCar => 'إضافة سيارة جديدة';

  @override
  String get basicInformation => 'المعلومات الأساسية';

  @override
  String get brand => 'العلامة التجارية';

  @override
  String get model => 'الطراز';

  @override
  String get brandRequired => 'العلامة التجارية مطلوبة';

  @override
  String get modelRequired => 'الطراز مطلوب';

  @override
  String get required => 'مطلوب';

  @override
  String get invalidYear => 'سنة غير صالحة';

  @override
  String get licensePlateRequired => 'رقم اللوحة مطلوب';

  @override
  String get categoryType => 'الفئة والنوع';

  @override
  String get bodyType => 'نوع الهيكل';

  @override
  String get invalid => 'غير صالح';

  @override
  String get pricingDzd => 'التسعير (د.ج)';

  @override
  String get oneDayPrice => 'سعر اليوم الواحد';

  @override
  String get threeDaysPrice => 'سعر 3 أيام (اختياري)';

  @override
  String get sevenDaysPrice => 'سعر 7 أيام (اختياري)';

  @override
  String get leaveEmptyForBase => 'اتركه فارغاً لاستخدام سعر اليوم الواحد';

  @override
  String get availability => 'التوفر';

  @override
  String get descriptionOptional => 'الوصف (اختياري)';

  @override
  String get addDescriptionHint => 'أضف أي تفاصيل إضافية حول السيارة';

  @override
  String get images => 'الصور';

  @override
  String get uploadImagesHint =>
      'قم بتحميل ما يصل إلى 10 صور. ستكون الصورة الأولى هي الغلاف الرئيسي.';

  @override
  String get addImages => 'إضافة صور';

  @override
  String get dailyCommute => 'التنقل اليومي';

  @override
  String get family => 'عائلي';

  @override
  String get business => 'أعمال';

  @override
  String get adventureOffRoad => 'مغامرة / طرق وعرة';

  @override
  String get vacation => 'عطلة';

  @override
  String get luxuryVip => 'فاخر / كبار الشخصيات';

  @override
  String get event => 'مناسبة';

  @override
  String get airportTransfer => 'نقل من المطار';

  @override
  String get hatchback => 'هاتشباك';

  @override
  String get coupe => 'كوبيه';

  @override
  String get convertible => 'كابريوليه';

  @override
  String get minivan => 'ميني فان';

  @override
  String get crossover => 'كروس أوفر';

  @override
  String get pickup => 'بيك أب';

  @override
  String get wagon => 'واجن';

  @override
  String get jeep => 'جيب';

  @override
  String get sport => 'رياضي';

  @override
  String get microcar => 'سيارة صغيرة جداً';

  @override
  String get other => 'آخر';

  @override
  String get gasoline => 'بنزين';

  @override
  String get color => 'اللون';

  @override
  String get myFleet => 'أسطولي';

  @override
  String get searchByBrandModel => 'البحث حسب الماركة أو الطراز...';

  @override
  String get changeStatus => 'تغيير الحالة';

  @override
  String changeStatusFor(Object brand, Object model) {
    return 'تغيير الحالة لـ $brand $model';
  }

  @override
  String deleteCarConfirm(Object brand, Object model) {
    return 'هل أنت متأكد أنك تريد حذف $brand $model؟';
  }

  @override
  String statusChangedTo(Object status) {
    return 'تم تغيير الحالة إلى $status';
  }

  @override
  String get noCarsFound => 'لم يتم العثور على سيارات';

  @override
  String get addFirstCar => 'أضف سيارتك الأولى للبدء';

  @override
  String get errorLoadingCars => 'خطأ في تحميل السيارات';

  @override
  String get searchRequestsHint => 'البحث حسب اسم السيارة أو المستخدم...';

  @override
  String get selectDateRange => 'اختر الفترة الزمنية';

  @override
  String get noRequestsFound => 'لم يتم العثور على طلبات';

  @override
  String get tryAdjustFilters => 'حاول تعديل الفلاتر';

  @override
  String get rejectionReason => 'سبب الرفض';

  @override
  String get approveRequest => 'الموافقة على الطلب';

  @override
  String get rejectRequest => 'رفض الطلب';

  @override
  String get completeRental => 'إكمال التأجير';

  @override
  String approveRequestConfirm(Object carName) {
    return 'الموافقة على طلب التأجير لـ $carName؟\n\nسيتم تغيير حالة السيارة إلى \"مؤجرة\".';
  }

  @override
  String get confirmAndRent => 'تأكيد وتأجير';

  @override
  String rejectRequestConfirm(Object carName) {
    return 'رفض طلب التأجير لـ $carName؟';
  }

  @override
  String completeRentalConfirm(Object carName) {
    return 'وضع علامة مكتمل للتأجير لـ $carName؟\n\nسيتم تغيير حالة السيارة إلى \"متاحة\".';
  }

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get requestInformation => 'معلومات الطلب';

  @override
  String get pricingSummary => 'ملخص التسعير';

  @override
  String get requestIdLabel => 'معرف الطلب';

  @override
  String get created => 'تم الإنشاء';

  @override
  String get lastUpdated => 'آخر تحديث';

  @override
  String get carName => 'اسم السيارة';

  @override
  String get licensePlate => 'لوحة الترخيص';

  @override
  String get failedToLoadRequest => 'فشل تحميل تفاصيل الطلب';

  @override
  String get welcomeToRev => 'مرحبًا بك في Rev Agency';

  @override
  String get loginToContinue => 'سجل الدخول للمتابعة في إدارة أسطولك';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get enterCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get enterNewPassword => 'أدخل كلمة المرور الجديدة (6 أحرف على الأقل)';

  @override
  String get reenterNewPassword => 'أعد إدخال كلمة المرور الجديدة';

  @override
  String get rentalPrice => 'سعر التأجير';

  @override
  String get description => 'الوصف';

  @override
  String get noDescription => 'لا يوجد وصف متاح.';

  @override
  String get carReviewed => 'تقييم السيارة';

  @override
  String reviewDetails(Object rating) {
    return 'التقييم: $rating/5';
  }
}
