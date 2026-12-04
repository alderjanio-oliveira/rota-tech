part of '../vehicle_details_page.dart';

/// Comandos de configuração do rastreador, enviados por SMS pro chip.
/// Só pro admin (operador da frota) — um cliente vendo os detalhes do
/// próprio veículo não pode reconfigurar o rastreador dele.
/// Fechado por padrão pra não poluir a tela — só quem precisa reconfigurar
/// (recém-cadastrado ou depois de um reset) abre.
class _SmsCommandsSection extends StatelessWidget {
  final VehicleDetailsController controller;

  const _SmsCommandsSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    if (!Get.find<UserSessionService>().isAdmin.value) return SizedBox.shrink();

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Theme.of(context).cardColor),
        child: ExpansionTile(
          title: Text(AppCopy.current.trackerSetupBySms, style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
            controller.liveDevice.phone?.isNotEmpty == true
                ? AppCopy.current.smsPhone(controller.liveDevice.phone!)
                : AppCopy.current.noSimPhoneNumberRegistered,
            style: TextStyle(fontSize: 12),
          ),
          childrenPadding: EdgeInsets.fromLTRB(14, 0, 14, 14),
          initiallyExpanded: true,
          children: controller.commands.map((command) => _CommandCard(command: command, controller: controller)).toList(),
        ),
      ),
    );
  }
}

class _CommandCard extends StatelessWidget {
  final SmsCommandTemplate command;
  final VehicleDetailsController controller;

  const _CommandCard({required this.command, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(TrackerCommandCopy.text(command.label), style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              if (command.required)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: StatusTone.warning.foreground(context).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppCopy.current.required,
                    style: TextStyle(fontSize: 11, color: StatusTone.warning.foreground(context), fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            TrackerCommandCopy.text(command.description),
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          if (command.params.isNotEmpty) ...[
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: command.params.map((param) {
                return SizedBox(
                  width: 150,
                  child: TextField(
                    controller: controller.paramControllers['${command.label}.${param.key}'],
                    decoration: InputDecoration(labelText: TrackerCommandCopy.text(param.label), isDense: true),
                    onChanged: (_) => controller.refreshPreview(command),
                  ),
                );
              }).toList(),
            ),
          ],
          SizedBox(height: 10),
          Obx(
            () => Text(
              controller.previewByCommand[command.label]?.value ?? '',
              style: TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => controller.copyCommand(command),
                icon: Icon(Icons.copy_outlined, size: 16),
                label: Text(AppCopy.current.copy),
              ),
              SizedBox(width: AppSpacing.xs),
              FilledButton.icon(
                onPressed: () => GenericModalMolecule.show(
                  context: context,
                  title: TrackerCommandCopy.text(command.label),
                  description: TrackerCommandCopy.text(command.description),
                  isDanger: command.template.startsWith('RELAY,1'),
                  primaryMethod: () => controller.sendBySms(command),
                  secondyMethod: () {},
                ),
                icon: Icon(Icons.sms_outlined, size: 16),
                label: Text(AppCopy.current.sendBySms),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
