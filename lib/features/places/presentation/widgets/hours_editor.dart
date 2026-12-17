import 'package:flutter/material.dart';
import 'package:gawwak_app/features/add_place/domain/entities/new_venue.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/venue_hours.dart';

/// محرر مواعيد العمل في صفحة إضافة مكان.
///
/// الافتراضي «كل الأيام زي بعض»، لأن أغلب الكافيهات كده فعلًا،
/// فبدل سبع صفوف بيبقى صف واحد. لو الأدمن فصل السويتش، بيظهر
/// صف لكل يوم ويقدر يقفل أي يوم لوحده.
///
/// بيبلّغ الأب بالقيمة الجاهزة للحفظ في الداتابيز من خلال [onChanged].
class HoursEditor extends StatefulWidget {
  final ValueChanged<List<DraftPeriod>> onChanged;

  const HoursEditor({super.key, required this.onChanged});

  /// القيمة الافتراضية: كل يوم من 9 الصبح لـ 11 بالليل.
  /// 540 = 9:00 ص، و1380 = 11:00 م.
  static const List<DraftPeriod> defaultPeriods = [
    (dayOfWeek: 0, opensAt: 540, closesAt: 1380),
    (dayOfWeek: 1, opensAt: 540, closesAt: 1380),
    (dayOfWeek: 2, opensAt: 540, closesAt: 1380),
    (dayOfWeek: 3, opensAt: 540, closesAt: 1380),
    (dayOfWeek: 4, opensAt: 540, closesAt: 1380),
    (dayOfWeek: 5, opensAt: 540, closesAt: 1380),
    (dayOfWeek: 6, opensAt: 540, closesAt: 1380),
  ];

  @override
  State<HoursEditor> createState() => _HoursEditorState();
}

/// مواعيد يوم واحد جوه المحرر.
class _DayHours {
  bool open;
  TimeOfDay opensAt;
  TimeOfDay closesAt;

  _DayHours({
    required this.open,
    required this.opensAt,
    required this.closesAt,
  });
}

class _HoursEditorState extends State<HoursEditor> {
  static const TimeOfDay _defaultOpen = TimeOfDay(hour: 9, minute: 0);
  static const TimeOfDay _defaultClose = TimeOfDay(hour: 23, minute: 0);

  bool _sameEveryDay = true;
  TimeOfDay _open = _defaultOpen;
  TimeOfDay _close = _defaultClose;
  final Map<int, _DayHours> _byDay = {};

  @override
  void initState() {
    super.initState();
    _resetDays();
  }

  void _resetDays() {
    for (var day = 0; day < 7; day++) {
      _byDay[day] = _DayHours(
        open: true,
        opensAt: _open,
        closesAt: _close,
      );
    }
  }

  /// بنبعت القيمة للأب بعد أي تغيير.
  void _emit() {
    widget.onChanged(_periods());
  }

  List<DraftPeriod> _periods() {
    if (_sameEveryDay) {
      return [
        for (var day = 0; day < 7; day++)
          (
            dayOfWeek: day,
            opensAt: _minutes(_open),
            closesAt: _minutes(_close),
          ),
      ];
    }

    final days = _byDay.keys.toList()..sort();
    return [
      for (final day in days)
        if (_byDay[day]!.open)
          (
            dayOfWeek: day,
            opensAt: _minutes(_byDay[day]!.opensAt),
            closesAt: _minutes(_byDay[day]!.closesAt),
          ),
    ];
  }

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _label(TimeOfDay time) {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final suffix = time.hour < 12 ? 'ص' : 'م';
    return '$hour12:${time.minute.toString().padLeft(2, '0')} $suffix';
  }

  Future<void> _pickTime({
    required TimeOfDay current,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked == null || !mounted) return;
    setState(() => onPicked(picked));
    _emit();
  }

  void _setSameEveryDay(bool value) {
    setState(() {
      _sameEveryDay = value;
      // لما نفصل السويتش، بنبدأ من نفس المواعيد الموحدة.
      if (!value) _resetDays();
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'كل الأيام زي بعض',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: _sameEveryDay,
                activeThumbColor: AppColors.primary,
                onChanged: _setSameEveryDay,
              ),
            ],
          ),
          if (_sameEveryDay)
            Row(
              children: [
                Expanded(
                  child: _TimeButton(
                    label: 'من',
                    value: _label(_open),
                    onTap: () => _pickTime(
                      current: _open,
                      onPicked: (picked) => _open = picked,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TimeButton(
                    label: 'لـ',
                    value: _label(_close),
                    onTap: () => _pickTime(
                      current: _close,
                      onPicked: (picked) => _close = picked,
                    ),
                  ),
                ),
              ],
            )
          else
            for (final day in venueWeekOrder)
              if (_byDay[day] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              venueDayNames[day],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Switch(
                            value: _byDay[day]!.open,
                            activeThumbColor: AppColors.primary,
                            onChanged: (value) {
                              setState(() => _byDay[day]!.open = value);
                              _emit();
                            },
                          ),
                        ],
                      ),
                      if (_byDay[day]!.open)
                        Row(
                          children: [
                            Expanded(
                              child: _TimeButton(
                                label: 'من',
                                value: _label(_byDay[day]!.opensAt),
                                onTap: () => _pickTime(
                                  current: _byDay[day]!.opensAt,
                                  onPicked: (picked) =>
                                      _byDay[day]!.opensAt = picked,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TimeButton(
                                label: 'لـ',
                                value: _label(_byDay[day]!.closesAt),
                                onTap: () => _pickTime(
                                  current: _byDay[day]!.closesAt,
                                  onPicked: (picked) =>
                                      _byDay[day]!.closesAt = picked,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.only(top: 2, bottom: 4),
                          child: Text(
                            'مقفول',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'لو القفل قبل الفتح، بنفهم إنه بعد نص الليل (مثلًا من 9:00 ص لـ 2:00 ص).',
              style: TextStyle(fontSize: 11.5, color: AppColors.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

/// زرار بيوريك الوقت الحالي، ولما تدوس بيفتح منتقي الوقت.
class _TimeButton extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _TimeButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.borderSubtle),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
