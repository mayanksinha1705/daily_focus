// lib/presentation/widgets/task_item_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../domain/entities/task_entity.dart';
import '../../core/theme/app_theme.dart';

class TaskItemWidget extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskItemWidget({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(task.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.mediumImpact();
              onDelete();
            },
            backgroundColor: AppTheme.danger,
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Delete',
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(16),
            ),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onToggle();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _getCardColor(),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _getBorderColor()),
          ),
          child: Row(
            children: [
              // Custom checkbox
              _buildCheckbox(),
              const SizedBox(width: 14),

              // Task title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        color: _getTextColor(),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: AppTheme.textSecondary,
                        decorationThickness: 2,
                      ),
                    ),
                    if (task.isFailed)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          'Not completed',
                          style: TextStyle(
                            color: AppTheme.danger.withOpacity(0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (task.completedAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          'Done at ${_formatTime(task.completedAt!)}',
                          style: TextStyle(
                            color: AppTheme.success.withOpacity(0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Status indicator
              _buildStatusIcon(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox() {
    if (task.isFailed) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: AppTheme.danger.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppTheme.danger.withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Icon(
          Icons.close_rounded,
          size: 14,
          color: AppTheme.danger.withOpacity(0.7),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: task.isCompleted
            ? AppTheme.success
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: task.isCompleted
              ? AppTheme.success
              : AppTheme.borderDark,
          width: 2,
        ),
      ),
      child: task.isCompleted
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: Colors.white,
            )
          : null,
    );
  }

  Widget _buildStatusIcon() {
    if (task.isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Done',
          style: TextStyle(
            color: AppTheme.success,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Color _getCardColor() {
    if (task.isCompleted) return AppTheme.cardDark;
    if (task.isFailed) return AppTheme.danger.withOpacity(0.05);
    return AppTheme.cardDark;
  }

  Color _getBorderColor() {
    if (task.isCompleted) return AppTheme.success.withOpacity(0.2);
    if (task.isFailed) return AppTheme.danger.withOpacity(0.2);
    return AppTheme.borderDark;
  }

  Color _getTextColor() {
    if (task.isCompleted) return AppTheme.textSecondary;
    if (task.isFailed) return AppTheme.danger.withOpacity(0.7);
    return AppTheme.textPrimary;
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hour:$m $period';
  }
}
