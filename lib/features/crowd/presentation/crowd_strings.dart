/// كل كلام «زحمة دلوقتي» في ملف واحد.
class CrowdStrings {
  CrowdStrings._();

  static const empty = 'فاضي';
  static const medium = 'متوسط';
  static const busy = 'زحمة';

  static const detailsTitle = 'زحمة دلوقتي';

  /// أقل من 3 إشارات: مفيش حكم، بنقول آخر تسجيل كان إمتى.
  static String lastSignal(String ago) => 'آخر تسجيل هنا كان $ago';
  static const noSignals = 'لسه مفيش تسجيلات هنا';
  static const signalsHint = 'الرقم من القعدات المسجلة، مش من تصويت.';

  /// «5 قاعدين» — الرقم قبل الحالة في الشيب.
  static String countLabel(int signals) => '$signals قاعدين';

  static String signalsOfCapacity(int signals, int capacity) {
    if (capacity <= 0) return '$signals قاعدين';
    return '$signals قاعدين من $capacity';
  }

  static String percent(int value) => '$value% من السعة';
}
