part of 'vehicle_details_page.dart';

class _VehicleTargetsPage extends StatelessWidget {
  final VehicleDetailsController controller;
  const _VehicleTargetsPage({required this.controller});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppCopy.current.targets)),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Obx(() {
          if (controller.isLoadingReminder.value) return const Center(child: CircularProgressIndicator());
          if (controller.reminderError.value != null) {
            return AppStateView(
              icon: Icons.error_outline,
              title: AppCopy.current.couldNotLoadData,
              actionLabel: AppCopy.current.tryAgain,
              onAction: controller.reloadReminders,
            );
          }
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(controller.activeReminder.value?.name ?? AppCopy.current.noTarget, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    controller.reminderTargetKm == null
                        ? '— km'
                        : '${AppCopy.number(controller.reminderTraveledKm ?? 0)} / ${AppCopy.number(controller.reminderTargetKm!, 0)} km',
                  ),
                  if (controller.reminderReached) ...[
                    const SizedBox(height: AppSpacing.lg),
                    StatusChip(label: AppCopy.current.mileageTargetReached, icon: Icons.flag_outlined, tone: StatusTone.warning),
                  ],
                  if (controller.activeReminder.value != null && Get.find<UserSessionService>().isAdmin.value) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: controller.isOpeningTargetMessage.value || controller.reminderTraveledKm == null
                          ? null
                          : controller.sendTargetByWhatsApp,
                      icon: const Icon(Icons.message_outlined),
                      label: Text(AppCopy.current.sendTargetWhatsapp),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: controller.isSavingReminder.value
                        ? null
                        : () => showModalBottomSheet<bool>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => ReminderFormSheet(controller: controller),
                          ),
                    icon: const Icon(Icons.add),
                    label: Text(
                      controller.activeReminder.value == null ? AppCopy.current.newMileageTarget : AppCopy.current.resetAndSetTarget,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: AppSpacing.xl),
        Text(AppCopy.current.completedMileageTargets, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        Obx(
          () => Column(
            children: [
              for (final reminder in controller.reminderHistory)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReminderHistoryItem(reminder: reminder),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
