import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:flutter/material.dart';

/// An unknown reported state does not prevent an explicit command.
class EngineActionModal {
  static Future<void> show({required BuildContext context, required VoidCallback onEngineOn, required VoidCallback onEngineOff}) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppCopy.current.unknownLockState, style: Theme.of(sheetContext).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text(AppCopy.current.unknownLockCommandHint),
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                icon: const Icon(Icons.lock_outline),
                label: Text(AppCopy.current.blockVehicle),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  onEngineOff();
                },
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                icon: const Icon(Icons.lock_open_outlined),
                label: Text(AppCopy.current.unblockVehicle),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  onEngineOn();
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: () => Navigator.of(sheetContext).pop(), child: Text(AppCopy.current.cancel)),
            ],
          ),
        ),
      ),
    );
  }
}
