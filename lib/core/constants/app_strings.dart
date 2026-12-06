/// نصوص مشتركة بين أكتر من شاشة، في مكان واحد.
/// القاعدة اللي مشيت عليها: أي نص بيظهر في مكان واحد بس سايبه في الشاشة اللي فيه،
/// فالقايمة دي كلها نصوص مستخدمة في أكتر من مكان (أو في أكتر من سطر في نفس المكان).
/// اللي مكتوب في شاشة واحدة بس (زي عناوين الشاشات ورسايل مخصوصة) سايب زي ما هو.
class AppStrings {
  AppStrings._();

  // ===== عام =====
  static const retry = 'جرّب تاني';

  // ===== الأماكن =====
  static const placesLoadError = 'مش عارفين نجيب الأماكن دلوقتي، جرّب تاني';
  static const noPlacesYet = 'لسه مفيش أماكن هنا';
  static const addPlace = 'إضافة مكان';

  // ===== حالة المكان (محسوبة من التقييمات) =====
  static const statusNoReviews = 'لسه مفيش تقييمات';
  static const statusNow = 'دلوقتي';
  static const statusFromLastReviews = 'حسب آخر التقييمات';
  static const statusQuiet = 'هادي';
  static const statusNotQuiet = 'مش هادي';
  static const statusQuietMedium = 'هدوء متوسط';

  // ===== التقييم =====
  static const ratePlace = 'قيّم المكان';
  static const metricQuietness = 'هدوء';
  static const metricWifi = 'واي فاي';
  static const metricOutlets = 'فيش';

  // ===== الحساب =====
  static const profileTab = 'حسابي';
  static const email = 'البريد الإلكتروني';
  static const password = 'كلمة المرور';
  static const forgotPassword = 'نسيت كلمة المرور؟';
  static const signOut = 'تسجيل الخروج';

  // ===== رسائل التحقق (AppValidators) =====
  static const nameRequired = 'يرجى إدخال اسمك بالكامل';
  static const nameTooShort = 'الاسم يجب أن يكون 2 أحرف على الأقل';
  static const emailRequired = 'يرجى إدخال البريد الإلكتروني';
  static const emailInvalid = 'صيغة البريد الإلكتروني غير صحيحة';
  static const passwordRequired = 'يرجى إدخال كلمة المرور';
  static const passwordTooShort = 'كلمة المرور لازم تكون 8 خانات على الأقل';
  static const passwordNeedsLettersAndNumbers =
      'يجب أن تحتوي كلمة المرور على حروف وأرقام';

  // ===== رسائل الأخطاء الجاية من السيرفر (AuthErrorHandler) =====
  static const errorWrongCredentials = 'الإيميل أو الباسورد غلط، تأكد وجرب تاني';
  static const errorEmailAlreadyRegistered =
      'الإيميل ده مسجل عندنا قبل كده، جرب تدخل بيه';
  static const errorEmailNotConfirmed =
      'أكد بريدك الإلكتروني من الرسالة اللي وصلتك وجرب تاني';
  static const errorNetwork = 'تأكد من اتصالك بالإنترنت وحاول تاني';
  static const errorTooManyAttempts = 'محاولات كتير! استنى دقيقة وجرب تاني';
  static const errorPasswordTooShort = 'كلمة المرور قصيرة جداً (محتاجة 8 خانات)';
  static const errorGeneric = 'حدث خطأ، يرجى المحاولة مرة أخرى';
}
