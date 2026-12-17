import 'package:flutter/material.dart';

import '../../domain/entities/venue_hours.dart';

/// بادج صغير بيقول المكان مفتوح دلوقتي ولا مقفول.
/// لو معندناش مواعيد المكان، مابيرجعش أي حاجة خالص.
class VenueOpenBadge extends StatelessWidget {
  final VenueOpenStatus status;

  const VenueOpenBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == VenueOpenStatus.unknown) return const SizedBox.shrink();

    final isOpen = status == VenueOpenStatus.open;
    final color = isOpen ? const Color(0xFF2E7D5B) : const Color(0xFF8A8F98);
    final label = isOpen ? 'مفتوح' : 'مقفول';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}