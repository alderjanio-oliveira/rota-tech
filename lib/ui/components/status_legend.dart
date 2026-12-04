import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

void showStatusLegend(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (context) => SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppCopy.current.statusLegend, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text(AppCopy.current.colourIconAndTextRepresentTheStateReportedByTheTracker),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              StatusChip(label: AppCopy.current.healthyConfirmed, icon: Icons.check_circle_outline, tone: StatusTone.success),
              StatusChip(label: AppCopy.current.attentionPending, icon: Icons.schedule, tone: StatusTone.warning),
              StatusChip(label: AppCopy.current.failureCritical, icon: Icons.error_outline, tone: StatusTone.danger),
              StatusChip(label: AppCopy.current.informationSelection, icon: Icons.info_outline, tone: StatusTone.info),
              StatusChip(label: AppCopy.current.unknownInactive, icon: Icons.help_outline, tone: StatusTone.neutral),
            ],
          ),
          const SizedBox(height: 20),
          Text(AppCopy.current.notConfirmedAsCurrent, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(AppCopy.current.lastKnownIgnition),
        ],
      ),
    ),
  ),
);
