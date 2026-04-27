import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/analytics.dart';

class KpiCardWidget extends StatelessWidget {
  final KpiCard kpi;
  const KpiCardWidget({super.key, required this.kpi});

  IconData _iconForLabel(String label) {
    final l = label.toLowerCase();
    if (l.contains('ball')) return Icons.star_rounded;
    if (l.contains('faol') || l.contains('o\'quvchi')) return Icons.people_alt_rounded;
    if (l.contains('xavotir') || l.contains('risk')) return Icons.warning_rounded;
    if (l.contains('vazifa') || l.contains('bajarilgan')) return Icons.assignment_turned_in_rounded;
    return Icons.insights_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final tone = AppColors.toneColor(kpi.tone);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_iconForLabel(kpi.label), color: tone, size: 20),
              ),
              const Spacer(),
              if (kpi.delta != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    kpi.delta!,
                    style: TextStyle(
                      color: tone,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            kpi.value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            kpi.label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
