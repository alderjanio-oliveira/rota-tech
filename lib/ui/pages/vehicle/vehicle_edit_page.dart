import 'package:app_tracking/app/services/device_admin_service.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:app_tracking/data/device_model.dart';
import 'package:app_tracking/data/vehicle_state.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VehicleEditPage extends StatefulWidget {
  final DeviceModel device;
  final VehicleState vehicles;
  final DeviceAdminService service;
  const VehicleEditPage({super.key, required this.device, required this.vehicles, required this.service});
  @override
  State<VehicleEditPage> createState() => _VehicleEditPageState();
}

class _VehicleEditPageState extends State<VehicleEditPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.device.name);
  late final _imei = TextEditingController(text: widget.device.uniqueId ?? '');
  late final _phone = TextEditingController(text: widget.device.phone ?? '');
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _imei.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppCopy.current.editVehicle)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    enabled: !_saving,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: AppCopy.current.name),
                    validator: (value) => value == null || value.trim().isEmpty ? AppCopy.current.nameRequired : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _imei,
                    enabled: !_saving,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: AppCopy.current.trackerImei),
                    validator: (value) => value == null || value.trim().isEmpty ? AppCopy.current.imeiRequired : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    enabled: !_saving,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: AppCopy.current.simPhoneNumber),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: Icon(_saving ? Icons.hourglass_top : Icons.save_outlined),
                    label: Text(_saving ? AppCopy.current.saving : AppCopy.current.saveChanges),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (!Get.find<UserSessionService>().isAdmin.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await widget.service.updateDevice(id: widget.device.id, name: _name.text, imei: _imei.text, phone: _phone.text);
      if (!mounted) return;
      if (result.ok) {
        widget.vehicles.updateDeviceMetadata(result.device!);
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _saving = false;
          _error = result.error ?? AppCopy.current.couldNotUpdateVehicle;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = AppCopy.current.couldNotUpdateVehicle;
        });
      }
    }
  }
}
