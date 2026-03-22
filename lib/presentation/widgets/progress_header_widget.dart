// lib/presentation/widgets/progress_header_widget.dart
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../providers/task_providers.dart';
import '../../core/theme/app_theme.dart';

class ProgressHeaderWidget extends StatelessWidget {
  final TaskStats stats;

  const ProgressHeaderWidget({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primary.withOpacity(0.15),
            AppTheme.primaryDark.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Circular progress
          CircularPercentIndicator(
            radius: 44,
            lineWidth: 7,
            percent: stats.completionRate.clamp(0, 1),
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${stats.completionPercent}%',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            progressColor: _getProgressColor(),
            backgroundColor: AppTheme.borderDark,
            animation: true,
            animationDuration: 800,
            circularStrokeCap: CircularStrokeCap.round,
          ),
          const SizedBox(width: 20),

          // Stats
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatRow(
                  icon: Icons.check_circle_outline_rounded,
                  color: AppTheme.success,
                  label: 'Completed',
                  value: '${stats.completed}',
                ),
                const SizedBox(height: 6),
                _StatRow(
                  icon: Icons.radio_button_unchecked_rounded,
                  color: AppTheme.primary,
                  label: 'Remaining',
                  value: '${stats.pending}',
                ),
                if (stats.failed > 0) ...[
                  const SizedBox(height: 6),
                  _StatRow(
                    icon: Icons.cancel_outlined,
                    color: AppTheme.danger,
                    label: 'Failed',
                    value: '${stats.failed}',
                  ),
                ],
              ],
            ),
          ),

          // Motivational text
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _getMotivationalText(),
                style: TextStyle(
                  color: _getProgressColor(),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: 4),
              Text(
                '${stats.total} task${stats.total == 1 ? '' : 's'} today',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getProgressColor() {
    if (stats.total == 0) return AppTheme.primary;
    if (stats.completionRate == 1.0) return AppTheme.success;
    if (stats.completionRate >= 0.5) return AppTheme.warning;
    return AppTheme.primary;
  }

  String _getMotivationalText() {
    if (stats.total == 0) return 'Start fresh';
    if (stats.completionRate == 1.0) return '🏆 Perfect!';
    if (stats.completionRate >= 0.75) return '💪 Almost!';
    if (stats.completionRate >= 0.5) return '🔥 Halfway!';
    if (stats.completionRate > 0) return '⚡ Keep going';
    return '🎯 Start now';
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
