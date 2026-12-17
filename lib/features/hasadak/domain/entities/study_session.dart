/// قعدة واحدة في مكان.
///
/// [endedAt] بـ null معناها القعدة لسه شغالة. ده مش تفصيلة صغيرة: هو اللي
/// بيخلي التايمر يكمّل حتى لو التطبيق اتقفل واتفتح تاني، بدل ما الوقت يضيع.
class StudySession {
  const StudySession({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.venueType,
    required this.startedAt,
    this.endedAt,
  });

  final String id;
  final String venueId;

  /// اسم المكان وقت القراءة. ممكن يبقى فاضي لو المكان اتشال من venues،
  /// والشاشة بتكتب «مكان» بدل ما تسيب خانة فاضية.
  final String venueName;
  final String venueType;

  final DateTime startedAt;
  final DateTime? endedAt;

  bool get isRunning => endedAt == null;

  /// مدة القعدة بالدقايق. القعدة الشغالة بتحسب لحد [now].
  int minutes({DateTime? now}) {
    final end = endedAt ?? (now ?? DateTime.now());
    final diff = end.difference(startedAt).inMinutes;
    return diff < 0 ? 0 : diff;
  }

  /// نفس القعدة بس مقفولة في وقت معين.
  /// بنستخدمها بعد «خلصت» عشان نعرض الملخص على طول من غير ما نستنى السيرفر.
  StudySession copyWith({DateTime? endedAt}) {
    return StudySession(
      id: id,
      venueId: venueId,
      venueName: venueName,
      venueType: venueType,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }
}
