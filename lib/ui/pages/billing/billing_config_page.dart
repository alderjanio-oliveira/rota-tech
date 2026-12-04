import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/controllers/billing_config_controller.dart';
import 'package:app_tracking/ui/model/billing_config_model.dart';
import 'package:flutter/material.dart';
import 'package:app_tracking/core/services/remainder_messenger_service.dart';
import 'package:get/get.dart';

class BillingConfigPage extends GetView<BillingConfigController> {
  const BillingConfigPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.billingSettings)),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.lg),
        children: [
          TextField(
            decoration: InputDecoration(labelText: AppCopy.current.companyName),
            onChanged: (v) => controller.companyName.value = v,
            controller: controller.companyNameInput,
          ),
          SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<PixKeyType>(
            initialValue: controller.pixKeyType.value,
            items: PixKeyType.values
                .map((e) => DropdownMenuItem(value: e, child: Text(ReminderMessageService().pixKeyTypeLabel(e))))
                .toList(),
            onChanged: (v) => controller.pixKeyType.value = v!,
            decoration: InputDecoration(labelText: AppCopy.current.pixKeyType),
          ),
          SizedBox(height: AppSpacing.md),
          TextField(
            decoration: InputDecoration(labelText: AppCopy.current.pixKey),
            onChanged: (v) => controller.pixKey.value = v,
            controller: controller.pixKeyInput,
          ),
          SizedBox(height: AppSpacing.md),
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: AppCopy.current.pricePerVehicle,
              helperText: AppCopy.current.clientTotalThisPriceNumberOfVehicles,
            ),
            onChanged: (v) => controller.pricePerDevice.value = double.tryParse(v.replaceAll(',', '.')) ?? 0.0,
            controller: controller.priceInput,
          ),
          SizedBox(height: AppSpacing.md),
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: AppCopy.current.dailyInterestAfterDueDate),
            onChanged: (v) => controller.dailyInterestPercent.value = double.tryParse(v.replaceAll(',', '.')) ?? 1.5,
            controller: controller.interestInput,
          ),
          SizedBox(height: AppSpacing.md),
          TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: AppCopy.current.gracePeriodBeforeBlockingDays,
              helperText: AppCopy.current.theDueDateStaysTheSameAccessIsBlockedAfterThisGracePeriod,
            ),
            onChanged: (v) => controller.toleranceDays.value = int.tryParse(v) ?? 10,
            controller: controller.toleranceInput,
          ),
          SizedBox(height: 20),
          Card(
            child: ListTile(
              title: Text(AppCopy.current.welcomeMessage),
              subtitle: Text(AppCopy.current.textUsedInSendContract),
              leading: const Icon(Icons.message_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _BillingMessagePage(controller: controller))),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          ElevatedButton(onPressed: controller.save, child: Text(AppCopy.current.save)),
        ],
      ),
    );
  }
}

class _BillingMessagePage extends StatelessWidget {
  final BillingConfigController controller;
  const _BillingMessagePage({required this.controller});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(AppCopy.current.welcomeMessage),
      actions: [
        IconButton(tooltip: AppCopy.current.restore, onPressed: controller.resetClientInfoMessage, icon: const Icon(Icons.restore)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        TextField(
          controller: controller.clientInfoMessageController,
          minLines: 12,
          maxLines: 24,
          decoration: InputDecoration(labelText: AppCopy.current.welcomeMessage, alignLabelWithHint: true),
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(
          onPressed: () {
            if (controller.save()) Navigator.of(context).pop();
          },
          child: Text(AppCopy.current.save),
        ),
      ],
    ),
  );
}
