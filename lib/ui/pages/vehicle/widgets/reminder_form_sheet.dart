import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/controllers/vehicles/vehicles_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReminderFormSheet extends StatefulWidget {
  final VehicleDetailsController controller;
  const ReminderFormSheet({super.key, required this.controller});
  @override
  State<ReminderFormSheet> createState() => _ReminderFormSheetState();
}

class _ReminderFormSheetState extends State<ReminderFormSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.controller.activeReminder.value?.name ?? AppCopy.current.oilChange);
  late final _target = TextEditingController(text: widget.controller.reminderTargetKm?.toStringAsFixed(0) ?? '1000');
  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppCopy.current.newMileageTarget, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                widget.controller.activeReminder.value == null
                    ? AppCopy.current.nameTheReminderAndEnterATargetInKm
                    : AppCopy.current.theCurrentReminderWillCloseAndANewOneWillStartNow,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: AppCopy.current.name),
                validator: (value) => value == null || value.trim().isEmpty ? AppCopy.current.enterAReminderName : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _target,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: AppCopy.current.targetKm),
                validator: (value) {
                  final number = double.tryParse((value ?? '').replaceAll(',', '.'));
                  return number == null || !number.isFinite || number <= 0 ? AppCopy.current.enterATargetGreaterThanZero : null;
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  liveRegion: true,
                  child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? AppCopy.current.saving : AppCopy.current.save)),
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(), child: Text(AppCopy.current.cancel)),
            ],
          ),
        ),
      ),
    ),
  );
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final saved = await widget.controller.saveReminder(name: _name.text.trim(), targetKm: double.parse(_target.text.replaceAll(',', '.')));
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
      Get.snackbar(AppCopy.current.targetSaved, AppCopy.current.mileageTargetSaved);
    } else {
      setState(() {
        _saving = false;
        _error = widget.controller.reminderError.value ?? AppCopy.current.couldNotSaveTheReminder;
      });
    }
  }
}
