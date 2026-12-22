import 'package:flutter/material.dart';

class ScanMetricsRow extends StatelessWidget {
  final int scannedCount;
  final int vulnerabilityCount;
  final Duration duration;

  const ScanMetricsRow({
    super.key,
    required this.scannedCount,
    required this.vulnerabilityCount,
    required this.duration,
  });

  String _formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 12,
      children: [
        _MetricItem(
          icon: Icons.inventory_2_outlined,
          iconColor: const Color(0xFF1677D2),
          label: 'Total analysés',
          value: '$scannedCount',
        ),
        _MetricItem(
          icon: Icons.warning_amber_rounded,
          iconColor: const Color(0xFFD97706),
          label: 'Vulnérabilités',
          value: '$vulnerabilityCount',
        ),
        _MetricItem(
          icon: Icons.schedule,
          iconColor: const Color(0xFF475569),
          label: 'Durée',
          value: _formatDuration(duration),
        ),
      ],
    );
  }
}

class _MetricItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _MetricItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F2942),
          ),
        ),
      ],
    );
  }
}