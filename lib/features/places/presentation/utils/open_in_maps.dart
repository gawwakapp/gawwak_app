import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// بيفتح المكان في تطبيق الخرايط اللي على الموبايل، أو في تاب جديد على الويب.
/// أندرويد: geo: بيفتح أي تطبيق خرايط (جوجل ماب غالبًا).
/// آيفون: لينك Apple Maps بيفتح تطبيق الخرايط.
/// لو مفيش تطبيق فتح، بنفتح رابط Google Maps في المتصفح.
/// بترجّع true لو حاجة اتفتحت.
Future<bool> openVenueInMaps({
  required double latitude,
  required double longitude,
  required String name,
}) async {
  final lat = latitude.toStringAsFixed(6);
  final lng = longitude.toStringAsFixed(6);
  final label = Uri.encodeComponent(name);

  final Uri native;
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    native = Uri.parse('https://maps.apple.com/?ll=$lat,$lng&q=$label');
  } else {
    native = Uri.parse('geo:$lat,$lng?q=$lat,$lng($label)');
  }
  final web = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
  );

  // على الويب مفيش تطبيق خرايط: بنفتح رابط Google Maps في تاب جديد على طول.
  // مفيش await قبل launchUrl عشان المتصفح يعتبرها من ضغطة المستخدم ومايحجبهاش.
  if (kIsWeb) {
    try {
      return await launchUrl(web, webOnlyWindowName: '_blank');
    } catch (_) {
      return false;
    }
  }

  // launchUrl بيرجّع false (أو بيرمي) لو مفيش حد يتعامل مع الرابط.
  try {
    if (await launchUrl(native, mode: LaunchMode.externalApplication)) {
      return true;
    }
  } catch (_) {}
  try {
    return await launchUrl(web, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
