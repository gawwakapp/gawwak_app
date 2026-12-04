import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// بيانات كل نوع مكان في مكان واحد: القيمة اللي في الداتابيز، الاسم، والأيقونة.
class VenueTypeMeta {
  final String value;
  final String label;
  final String pluralLabel;
  final IconData icon;

  const VenueTypeMeta._(this.value, this.label, this.pluralLabel, this.icon);
}

/// الأنواع اللي التطبيق بيعرضها. لو نوع جديد اتضاف في الداتابيز، زوّده هنا.
const venueTypes = <VenueTypeMeta>[
  VenueTypeMeta._('cafe', 'كافيه', 'كافيهات', PhosphorIconsRegular.coffee),
  VenueTypeMeta._('library', 'مكتبة', 'مكتبات', PhosphorIconsRegular.books),
  VenueTypeMeta._('workspace', 'وورك سبيس', 'مساحات عمل', PhosphorIconsRegular.laptop),
];

VenueTypeMeta? _metaFor(String type) {
  for (final meta in venueTypes) {
    if (meta.value == type) return meta;
  }
  return null;
}

String venueTypeLabel(String type) => _metaFor(type)?.label ?? 'مكان';

String venueTypePluralLabel(String type) => _metaFor(type)?.pluralLabel ?? 'أماكن';

IconData venueTypeIcon(String type) =>
    _metaFor(type)?.icon ?? PhosphorIconsRegular.mapPin;

/// تدرّج لوني بسيط مكان صورة المكان، لحد ما نضيف صور حقيقية من venue_photos.
List<Color> venueTypeGradient(String type) {
  switch (type) {
    case 'cafe':
      return const [Color(0xFFD9BFA6), Color(0xFFB98F6A)];
    case 'library':
      return const [Color(0xFFCBD9E8), Color(0xFF9FB6CF)];
    case 'workspace':
      return const [Color(0xFFCDE7DA), Color(0xFF9CCDB6)];
    default:
      return const [Color(0xFFE6E9E7), Color(0xFFC9D0CC)];
  }
}

/// لو اللي المستخدم كتبه في البحث هو اسم النوع نفسه، بنرجّع قيمة النوع
/// عشان البحث يجيب كل أماكن النوع ده، مش بس اللي اسمها فيه الكلمة.
String? venueTypeFromSearch(String term) {
  final value = term.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (value.isEmpty) return null;

  for (final meta in venueTypes) {
    if (value == meta.label || value == meta.pluralLabel) return meta.value;
  }
  return null;
}