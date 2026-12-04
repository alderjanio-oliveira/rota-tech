part of '../vehicle_details_page.dart';

class _LinkedClientCard extends StatelessWidget {
  final VehicleDetailsController controller;

  const _LinkedClientCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final isAdmin = Get.find<UserSessionService>().isAdmin.value;

    return Obx(() {
      final client = controller.linkedClient.value;
      final isLoading = controller.isLoadingClient.value;
      final canNavigate = isAdmin && client != null;
      final color = Theme.of(context).colorScheme.primary;

      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black.withValues(alpha: 0.04))],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: canNavigate ? () => Get.toNamed(Routes.clientsDetails, arguments: client) : null,
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.person_outline, size: 22, color: color),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppCopy.current.linkedTo, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      SizedBox(height: 2),
                      Text(
                        isLoading ? AppCopy.current.loading : (client?.name ?? AppCopy.current.noLinkedClient),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: canNavigate ? color : null,
                          decoration: canNavigate ? TextDecoration.underline : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canNavigate) Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      );
    });
  }
}
