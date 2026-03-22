// lib/presentation/pages/history_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/task_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/task_entity.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: AppTheme.bgDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
        error: (e, _) =>
            Center(child: Text('Error: $e')),
        data: (history) {
          if (history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 64, color: AppTheme.textSecondary.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text(
                    'No history yet',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Complete your first day to see history',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          final sortedDays = history.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDays.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final dayKey = sortedDays[index];
              final tasks = history[dayKey]!;
              return _DayHistoryCard(dayKey: dayKey, tasks: tasks);
            },
          );
        },
      ),
    );
  }
}

class _DayHistoryCard extends StatefulWidget {
  final String dayKey;
  final List<TaskEntity> tasks;

  const _DayHistoryCard({required this.dayKey, required this.tasks});

  @override
  State<_DayHistoryCard> createState() => _DayHistoryCardState();
}

class _DayHistoryCardState extends State<_DayHistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final completed = widget.tasks.where((t) => t.isCompleted).length;
    final failed = widget.tasks.where((t) => t.isFailed).length;
    final total = widget.tasks.length;
    final rate = total > 0 ? completed / total : 0.0;

    // Determine day color based on performance
    final Color dayColor;
    if (rate == 1.0) {
      dayColor = AppTheme.success;
    } else if (rate >= 0.5) {
      dayColor = AppTheme.warning;
    } else {
      dayColor = AppTheme.danger;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dayColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Day indicator
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: dayColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Date info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppDateUtils.formatDayLabel(widget.dayKey),
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          AppDateUtils.formatShortDate(widget.dayKey),
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stats
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(rate * 100).round()}%',
                        style: TextStyle(
                          color: dayColor,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$completed/$total done',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),

          // Expanded task list
          if (_expanded) ...[
            const Divider(height: 1, color: AppTheme.borderDark),
            ...widget.tasks.map((task) => _buildTaskRow(task)),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskRow(TaskEntity task) {
    final Color statusColor;
    final IconData statusIcon;

    if (task.isCompleted) {
      statusColor = AppTheme.success;
      statusIcon = Icons.check_circle_rounded;
    } else if (task.isFailed) {
      statusColor = AppTheme.danger;
      statusIcon = Icons.cancel_rounded;
    } else {
      statusColor = AppTheme.textSecondary;
      statusIcon = Icons.radio_button_unchecked_rounded;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
      child: Row(
        children: [
          Icon(statusIcon, size: 18, color: statusColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                color: task.isCompleted
                    ? AppTheme.textSecondary
                    : AppTheme.textPrimary,
                fontSize: 14,
                decoration:
                    task.isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: AppTheme.textSecondary,
              ),
            ),
          ),
          if (task.completedAt != null)
            Text(
              _formatTime(task.completedAt!),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hour:$m $period';
  }
}
