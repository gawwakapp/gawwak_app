/// كل الكلام اللي المستخدم بيشوفه في حصادك، في ملف واحد.
///
/// القاعدة اللي في التطبيق: النص اللي في شاشة واحدة بيفضل في الشاشة.
/// حصادك استثناء مقصود: القرارات اللي لسه مفتوحة (اسم الفعل «قعدة»،
/// اللقب، مكان الدخول) بتتكرر في كذا شاشة، فكلها هنا عشان أي تغيير
/// يبقى سطر واحد مش عشرة.
class HasadakStrings {
  HasadakStrings._();

  // ===== عام =====
  static const featureName = 'حصادك';
  static const screenTitle = 'حصادك';
  static const fallbackVenueName = 'مكان';

  static const hourUnit = 'ساعة';
  static const minuteUnit = 'دقيقة';
  static const shortHourUnit = 'س';
  static const shortMinuteUnit = 'د';
  static const zeroMinutes = '0 دقيقة';
  static const today = 'النهاردة';
  static const yesterday = 'امبارح';

  // ===== كارت الهوم =====
  static const homeCardTitle = 'حصادك الأسبوع ده';
  static const homeCardLoading = 'بنجهّز حصادك...';
  static const homeCardError = 'مش عارفين نجيب حصادك دلوقتي';
  static const homeCardEmpty = 'لسه مسجلتش قعدة، سجّلها من صفحة المكان';
  static const homeCardRunning = 'قعدتك شغالة';

  static String homeCardSummary(String duration, int places) {
    return '$duration · ${_placesLabel(places)}';
  }

  static String homeCardRunningSubtitle(String venueName, String since) {
    return '$venueName · بدأت $since';
  }

  // ===== كارت الأسبوع =====
  static const weekLabel = 'الأسبوع ده';
  static const weekEmpty = 'لسه مفيش قعدات الأسبوع ده';
  static const weekEmptyHint = 'سجّل قعدتك من صفحة أي مكان، وهتظهر هنا';
  static const deltaSame = 'زي الأسبوع اللي فات';

  static String deltaUp(String duration) {
    return 'أكتر من الأسبوع اللي فات بـ $duration';
  }

  static String deltaDown(String duration) {
    return 'أقل من الأسبوع اللي فات بـ $duration';
  }

  // ===== كارت اللقب =====
  static const titleLabel = 'لقب الأسبوع ده';
  static const titleEmpty = 'لسه مفيش لقب';
  static const titleEmptyReason = 'أول قعدة الأسبوع ده وهتاخد لقبك';

  static String streak(int weeks) {
    if (weeks <= 0) return '';
    if (weeks == 1) return 'أسبوع ورا بعض';
    if (weeks == 2) return 'أسبوعين ورا بعض';
    return '$weeks أسابيع ورا بعض';
  }

  // ===== اللقاب نفسها =====
  static const titleOwl = 'بومة الليل';
  static const titleOwlReason = 'أكتر قعداتك بعد 10 بالليل';
  static const titleEarly = 'بدري على طول';
  static const titleEarlyReason = 'أكتر قعداتك قبل 11 الصبح';
  static const titleMachine = 'ماكينة قعدات';
  static const titleMachineReason = 'أكتر من 10 ساعات الأسبوع ده';
  static const titleExplorer = 'رحّالة';
  static const titleExplorerReason = 'قعدت في 3 أماكن أو أكتر';
  static const titleSteady = 'قاعد على وضعك';
  static const titleSteadyReason = 'قعداتك منتظمة الأسبوع ده';

  // ===== كارت المكان المفضل =====
  static const favouriteLabel = 'أكتر مكان قعدت فيه';

  static String favouriteMinutes(int minutes) {
    return '${_duration(minutes)} هنا';
  }

  // ===== المشاركة =====
  static const shareButton = 'شارك حصادك';
  static const shareMessage = 'حصاد الأسبوع على جوك';
  static const shareScreenTitle = 'كارت حصادك';
  static const sharePreviewNote = 'الكارت ده هو اللي بيتنشر على ستوري إنستجرام.';
  static const shareEmpty = 'لسه مفيش حصاد تشاركه الأسبوع ده';
  static const shareFailed = 'مقدرناش نجهّز الصورة، جرّب تاني';
  static const shareNeedsPackage =
      'الصورة اتصوّرت، بس المشاركة نفسها محتاجة share_plus يتضاف في pubspec.';

  // ===== آخر القعدات =====
  static const lastSessionsTitle = 'آخر قعداتك';
  static const lastSessionsEmpty = 'لسه مفيش قعدات مسجلة الأسبوع ده';
  static const showAll = 'شوف الكل';
  static const showLess = 'اعرض أقل';

  // ===== كارت القعدة في صفحة المكان =====
  static const checkinTitle = 'قاعد هنا؟';
  static const checkinSubtitle = 'سجّل قعدتك، وأنا أحسبها في حصادك.';
  static const checkinButton = 'سجّل قعدتك';
  static const checkinNote = 'القعدة بتتحسب في حصادك بس، مش تقييم للمكان.';
  static const checkinUnknown = 'مش عارفين نعرف حالة قعدتك دلوقتي';
  static const checkinRetry = 'جرّب تاني';

  static const runningTitle = 'قعدتك شغالة';
  static const runningNote = 'التايمر بيكمل حتى لو قفلت التطبيق.';
  static const finishButton = 'خلصت';
  static const cancelButton = 'إلغاء';

  static const cancelConfirmTitle = 'تسييب القعدة؟';
  static const cancelConfirmBody = 'القعدة مش هتتسجل في حصادك.';
  static const cancelConfirmYes = 'أيوه، سيبها';
  static const cancelConfirmNo = 'رجعها';

  static const doneTitle = 'قعدتك اتسجلت';
  static const doneChip = 'اتضافت في حصادك';
  static const doneLink = 'شوف حصادك';
  static const tooShort = 'القعدة قصيرة جدًا، مسجّلناهاش';

  static const startFailed = 'مقدرناش نسجّل القعدة، جرّب تاني';
  static const finishFailed = 'مقدرناش نقفل القعدة، جرّب تاني';
  static const cancelFailed = 'مقدرناش نلغي القعدة، جرّب تاني';

  static const runningElsewhereTitle = 'قعدتك شغالة في مكان تاني';
  static const runningElsewhereHint =
      'اقفل القعدة اللي شغالة الأول، وبعدين سجّل قعدة هنا.';
  static const runningElsewhereAction = 'افتح المكان';

  static String runningSince(String time) => 'بدأت $time';

  static String doneSummary(String duration, String from, String to) {
    return '$duration · $today $from – $to';
  }

  // ===== كارت المشاركة =====
  static const storyBrand = 'جوك';
  static const storyWeekLabel = 'حصاد الأسبوع';
  static const storyTitleLabel = 'لقب الأسبوع ده';
  static const storyFavouriteLabel = 'أكتر مكان قعدت فيه';
  static const storyLastLabel = 'آخر قعدة';

  static String storyPlaces(int places) {
    return 'في ${_placesLabel(places)}';
  }

  static String storyFavouriteMinutes(int minutes) {
    return '${_duration(minutes)} هنا';
  }

  // ===== أدوات داخلية =====
  static String _placesLabel(int places) {
    if (places <= 0) return 'مكان واحد';
    if (places == 1) return 'مكان واحد';
    if (places == 2) return 'مكانين';
    return '$places أماكن';
  }

  static String _duration(int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) return '$rest $minuteUnit';
    if (rest == 0) return '$hours $hourUnit';
    return '$hours $hourUnit $rest $minuteUnit';
  }
}
