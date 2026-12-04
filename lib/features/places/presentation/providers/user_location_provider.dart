import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// مكان المستخدم الحالي، أو null لو مش متاح لأي سبب
/// (رفض الإذن، الموقع مقفول، تايم أوت، أو أي خطأ).
/// بيتطلب مرة واحدة بس في الجلسة، وبيطلب الإذن مرة واحدة بس.
/// الشاشات بتخفي المسافة لما القيمة null بدل ما تعرض error.
final userLocationProvider = FutureProvider<LatLng?>((ref) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever ||
        permission == LocationPermission.unableToDetermine) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  } catch (_) {
    return null;
  }
});

/// المسافة بالمتر بين المستخدم والمكان.
double distanceMeters(LatLng from, double lat, double lng) =>
    Geolocator.distanceBetween(from.latitude, from.longitude, lat, lng);

/// «350 م» أو «2.4 كم».
String formatDistance(double meters) {
  if (meters < 1000) {
    final rounded = (meters / 10).round() * 10;
    return '${rounded < 10 ? 10 : rounded} م';
  }
  final km = meters / 1000;
  return '${km < 10 ? km.toStringAsFixed(1) : km.round().toString()} كم';
}
