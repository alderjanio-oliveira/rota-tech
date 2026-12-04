import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/ui/components/status_chip.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/ui/atoms/inputs/text_input_field.dart';
import 'package:flutter/material.dart';

class ComponentsPage extends StatelessWidget {
  const ComponentsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppCopy.current.visualComponents)),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Text('RotaTec', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xl),
        TextInputField(label: AppCopy.current.name),
        const SizedBox(height: AppSpacing.lg),
        TextInputField(label: AppCopy.current.email, errorText: AppCopy.current.checkYourEntriesAndTryAgain),
        const SizedBox(height: AppSpacing.xl),
        FilledButton(onPressed: () {}, child: Text(AppCopy.current.confirm)),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(onPressed: () {}, child: Text(AppCopy.current.cancel)),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tone in StatusTone.values) StatusChip(label: tone.name, icon: Icons.info_outline, tone: tone),
          ],
        ),
      ],
    ),
  );
}
