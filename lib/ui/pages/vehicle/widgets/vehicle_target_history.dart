part of '../vehicle_details_page.dart';

/// Item do histórico de metas de km já concluídas/canceladas.
class _ReminderHistoryItem extends StatelessWidget {
  final DistanceReminder reminder;

  const _ReminderHistoryItem({required this.reminder});

  @override
  Widget build(BuildContext context) {
    final isDone = reminder.status == DistanceReminder.statusDone;
    final date = reminder.confirmedAt ?? reminder.cancelledAt;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: Theme.of(context).cardColor),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle_outline : Icons.cancel_outlined,
            color: isDone ? StatusTone.success.foreground(context) : Colors.grey,
            size: 22,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.name, style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(height: 2),
                Text(
                  isDone
                      ? '${AppCopy.number(reminder.traveledDistance / 1000, 2)} / ${AppCopy.number(reminder.thresholdDistance / 1000, 0)} km'
                      : AppCopy.current.cancelled,
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (date != null) Text(_formatDate(date), style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) => AppCopy.date(date);
}
