import 'package:flutter/material.dart';

import '../models/report_enums.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.dense = false});

  final ReportStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return _ChipBase(
      label: status.label,
      color: status.color,
      icon: status.icon,
      dense: dense,
    );
  }
}

class UrgencyChip extends StatelessWidget {
  const UrgencyChip(this.urgency, {super.key, this.dense = false});

  final Urgency urgency;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return _ChipBase(
      label: 'Urgencia ${urgency.label.toLowerCase()}',
      color: urgency.color,
      icon: urgency.icon,
      dense: dense,
    );
  }
}

class JurisdictionChip extends StatelessWidget {
  const JurisdictionChip(this.jurisdiction, {super.key, this.dense = false});

  final Jurisdiction jurisdiction;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return _ChipBase(
      label: jurisdiction.label,
      color: jurisdiction.color,
      icon: jurisdiction.icon,
      dense: dense,
    );
  }
}

class _ChipBase extends StatelessWidget {
  const _ChipBase({
    required this.label,
    required this.color,
    required this.icon,
    required this.dense,
  });

  final String label;
  final Color color;
  final IconData icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: dense ? 12 : 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: dense ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
