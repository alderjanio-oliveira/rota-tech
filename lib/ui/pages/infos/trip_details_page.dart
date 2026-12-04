import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/components/app_state_view.dart';
import 'package:app_tracking/ui/molecules/modal/modal_generic_molecule.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/app/services/traccar_service.dart';
import 'package:app_tracking/core/ui/drawer/scaffold/app_scaffold.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/distance_reminder_model.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:app_tracking/ui/pages/infos/molecule/trip_item_molecule.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Lista os veículos com um lembrete de quilometragem ativo — busca
/// /api/distancereminders por device (não existe uma listagem em lote com o
/// device já identificado, então é uma chamada por veículo).
class TripDetailsPage extends StatefulWidget {
  const TripDetailsPage({super.key});

  @override
  State<TripDetailsPage> createState() => _TripDetailsPageState();
}

class _TripDetailsPageState extends State<TripDetailsPage> {
  final _vehicleState = Get.find<VehicleState>();
  final _traccarService = Get.find<TraccarService>();

  bool _isLoading = true;
  bool _hasError = false;
  final List<DeviceReminder> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);

    try {
      _hasError = false;
      final results = <DeviceReminder>[];
      for (final device in _vehicleState.list) {
        final totalDistance = device.attributes.totalDistance;
        if (totalDistance == null) continue;

        final raw = await _traccarService.getDistanceReminders(device.id);
        final pending = raw.map(DistanceReminder.fromJson).where((r) => r.isPending).toList();
        if (pending.isEmpty) continue;

        results.add(DeviceReminder(device: device, reminder: pending.first, totalDistance: totalDistance));
      }

      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(results);
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _sendMessage(DeviceReminder item) async {
    final controller = VehicleDetailsController(traccarService: _traccarService, device: item.device, vehicleState: _vehicleState);
    controller.activeReminder.value = item.reminder;
    try {
      await controller.sendTargetByWhatsApp();
    } finally {
      controller.onClose();
    }
  }

  Future<void> _cancel(DeviceReminder item) async {
    final success = await _traccarService.cancelDistanceReminder(item.reminder.id);
    if (!success) {
      Get.snackbar(AppCopy.current.error, AppCopy.current.couldNotCancelTheReminder);
      return;
    }
    if (mounted) setState(() => _items.remove(item));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: Text(AppCopy.current.mileage)),
      body: _hasError
          ? AppStateView(
              icon: Icons.cloud_off_outlined,
              title: AppCopy.current.couldNotLoadData,
              actionLabel: AppCopy.current.tryAgain,
              onAction: _load,
            )
          : _isLoading
          ? Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? Center(
              child: Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text(AppCopy.current.noActiveMileageReminders)),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: EdgeInsets.all(AppSpacing.lg),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return TripItemMolecule(
                    item: item,
                    onMessage: Get.find<UserSessionService>().isAdmin.value ? () => _sendMessage(item) : null,
                    onCancel: () => GenericModalMolecule.show(
                      context: context,
                      title: AppCopy.current.cancelReminder,
                      primaryMethod: () => _cancel(item),
                      secondyMethod: () {},
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class DeviceReminder {
  final DeviceModel device;
  final DistanceReminder reminder;
  final double totalDistance;

  const DeviceReminder({required this.device, required this.reminder, required this.totalDistance});
}
