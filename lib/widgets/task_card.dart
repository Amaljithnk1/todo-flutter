import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final Task? blockingTask;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Function(TaskStatus) onStatusChange;

  const TaskCard({
    super.key,
    required this.task,
    this.blockingTask,
    required this.onTap,
    required this.onDelete,
    required this.onStatusChange,
  });

  Color get _statusColor {
    switch (task.status) {
      case TaskStatus.todo:
        return AppTheme.statusTodo;
      case TaskStatus.inProgress:
        return AppTheme.statusInProgress;
      case TaskStatus.done:
        return AppTheme.statusDone;
    }
  }

  bool get _isBlocked {
    if (blockingTask == null) return false;
    return blockingTask!.status != TaskStatus.done;
  }

  @override
  Widget build(BuildContext context) {
    return Animate(
      effects: const [
        FadeEffect(duration: Duration(milliseconds: 400)),
        SlideEffect(
          begin: Offset(0, 0.1),
          end: Offset.zero,
          duration: Duration(milliseconds: 400),
        ),
      ],
      child: GestureDetector(
        onTap: _isBlocked ? null : onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _isBlocked ? AppTheme.blocked : AppTheme.cardWhite,
            borderRadius: BorderRadius.circular(24),
            boxShadow: _isBlocked
                ? []
                : [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: _isBlocked
                                  ? AppTheme.textMuted
                                  : AppTheme.textDark,
                              decoration: task.status == TaskStatus.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                    ),
                    _buildStatusChip(),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: AppTheme.coral,
                      iconSize: 20,
                    ),
                  ],
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    task.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _isBlocked
                              ? AppTheme.textMuted.withOpacity(0.5)
                              : AppTheme.textMuted,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: _isBlocked
                          ? AppTheme.textMuted.withOpacity(0.5)
                          : AppTheme.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('MMM d, yyyy').format(task.dueDate),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                            color: _isBlocked
                                ? AppTheme.textMuted.withOpacity(0.5)
                                : AppTheme.textMuted,
                          ),
                    ),
                    if (_isBlocked) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.coral.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_outline_rounded,
                                size: 10, color: AppTheme.coral),
                            const SizedBox(width: 4),
                            Text(
                              'Blocked by ${blockingTask!.title}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.coral,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    return GestureDetector(
      onTap: _isBlocked ? null : () {
        final nextStatus = task.status == TaskStatus.todo
            ? TaskStatus.inProgress
            : task.status == TaskStatus.inProgress
                ? TaskStatus.done
                : TaskStatus.todo;
        onStatusChange(nextStatus);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _statusColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _statusColor, width: 1.5),
        ),
        child: Text(
          task.status.label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _statusColor == AppTheme.statusTodo
                ? AppTheme.textDark
                : AppTheme.textDark,
          ),
        ),
      ),
    );
  }
}