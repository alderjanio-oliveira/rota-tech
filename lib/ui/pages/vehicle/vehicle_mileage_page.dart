part of 'vehicle_details_page.dart';

class _VehicleMileagePage extends StatelessWidget {
  final VehicleDetailsController controller;
  const _VehicleMileagePage({required this.controller});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(AppCopy.current.mileageHistory),
      actions: [
        Obx(
          () => IconButton(
            tooltip: AppCopy.current.report,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: controller.dailyKmList.isEmpty
                ? null
                : () => KmReportPdfService.generate(deviceName: controller.liveDevice.name, data: controller.dailyKmList),
          ),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text(AppCopy.current.chooseAPeriodToRetrieveMileageFromTheServer),
        const SizedBox(height: 20),
        DateFilterCard(controller: controller),
        const SizedBox(height: 20),
        Obx(() {
          if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());
          if (controller.mileageError.value != null) {
            return AppStateView(
              icon: Icons.cloud_off_outlined,
              title: AppCopy.current.couldNotLoadData,
              actionLabel: AppCopy.current.tryAgain,
              onAction: controller.searchKmByPeriod,
            );
          }
          if (controller.dailyKmList.isEmpty) return AppStateView(icon: Icons.insights_outlined, title: AppCopy.current.noDataInThisPeriod);
          return Column(
            children: [
              Text(
                '${AppCopy.current.total}: ${AppCopy.number(controller.totalKm.value, 2)} km',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final item in controller.dailyKmList)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: KmDayItem(item: item),
                ),
            ],
          );
        }),
      ],
    ),
  );
}
