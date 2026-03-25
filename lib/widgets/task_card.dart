import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final Task? blockingTask;
  final bool isUpdating;

  /// Search query from HomeScreen. Used to highlight matches in the title.
  final String highlightQuery;

  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Function(TaskStatus) onStatusChange;

  const TaskCard({
    super.key,
    required this.task,
    this.blockingTask,
    this.isUpdating = false,
    this.highlightQuery = '',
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
        onTap: (_isBlocked || isUpdating) ? null : onTap,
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
                    Expanded(child: _buildTitle(context)),
                    _buildStatusChip(),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: isUpdating ? null : onDelete,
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

  Widget _buildTitle(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: _isBlocked ? AppTheme.textMuted : AppTheme.textDark,
          decoration:
              task.status == TaskStatus.done ? TextDecoration.lineThrough : null,
        );

    if (baseStyle == null) {
      return Text(task.title);
    }

    final q = highlightQuery.trim();
    if (q.isEmpty) {
      return Text(
        task.title,
        style: baseStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final spans = _highlightSpans(
      source: task.title,
      query: q,
      normal: baseStyle,
      highlight: baseStyle.copyWith(
        color: AppTheme.textDark,
        fontWeight: FontWeight.w900,
        backgroundColor: AppTheme.secondary.withOpacity(0.55),
        decoration: baseStyle.decoration, // keep line-through if done
      ),
    );

    // If no match, just render normal text.
    if (spans.length == 1 && spans.first.text == task.title) {
      return Text(
        task.title,
        style: baseStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  List<TextSpan> _highlightSpans({
    required String source,
    required String query,
    required TextStyle normal,
    required TextStyle highlight,
  }) {
    final srcLower = source.toLowerCase();
    final qLower = query.toLowerCase();

    int start = 0;
    final spans = <TextSpan>[];

    while (true) {
      final index = srcLower.indexOf(qLower, start);
      if (index < 0) break;

      // non-match before
      if (index > start) {
        spans.add(TextSpan(
          text: source.substring(start, index),
          style: normal,
        ));
      }

      // match
      final matchEnd = index + query.length;
      spans.add(TextSpan(
        text: source.substring(index, matchEnd),
        style: highlight,
      ));

      start = matchEnd;
      if (start >= source.length) break;
    }

    // trailing non-match
    if (spans.isEmpty) {
      return [TextSpan(text: source, style: normal)];
    }
    if (start < source.length) {
      spans.add(TextSpan(
        text: source.substring(start),
        style: normal,
      ));
    }
    return spans;
  }

  Widget _buildStatusChip() {
    final disabled = _isBlocked || isUpdating;

    return GestureDetector(
      onTap: disabled
          ? null
          : () {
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
        child: isUpdating
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                task.status.label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
      ),
    );
  }
}