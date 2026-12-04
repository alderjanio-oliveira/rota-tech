import 'package:app_tracking/ui/theme/app_spacing.dart';
import 'package:app_tracking/ui/components/app_state_view.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';
import 'package:app_tracking/core/i18n/app_copy.dart';
import 'package:app_tracking/core/routes/app_routes.dart';
import 'package:app_tracking/ui/controllers/clients_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ClientsAdminPage extends StatelessWidget {
  const ClientsAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ClientsAdminController(Get.find()));

    return Scaffold(
      appBar: AppBar(title: Text(AppCopy.current.clients)),

      floatingActionButton: FloatingActionButton.extended(
        icon: Icon(Icons.person_add_alt_1),
        label: Text(AppCopy.current.add),
        onPressed: () => Get.toNamed(Routes.clientsCreate),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.error.value.isNotEmpty) {
          return AppStateView(
            icon: Icons.cloud_off_outlined,
            title: controller.error.value,
            actionLabel: AppCopy.current.tryAgain,
            onAction: controller.loadClients,
          );
        }
        if (controller.clients.list.isEmpty) {
          return Center(child: Text(AppCopy.current.noClientsFound));
        }

        /// 🔥 FILTROS LOCAIS (simples e eficiente)
        final search = controller.search.value.toLowerCase();

        final filtered = controller.clients.list.where((c) {
          final matchSearch = c.name.toLowerCase().contains(search);

          if (controller.filter.value == 'todos') return matchSearch;

          if (controller.filter.value == 'vencidos') {
            return matchSearch && c.daysToExpire < 0;
          }

          if (controller.filter.value == 'ativos') {
            return matchSearch && c.daysToExpire >= 0;
          }

          return true;
        }).toList();

        return ListView(
          padding: EdgeInsets.all(AppSpacing.lg),
          children: [
            if (controller.isLoadingDevices.value) const LinearProgressIndicator(),
            if (controller.devicesError.value.isNotEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: Text(controller.devicesError.value),
                  trailing: IconButton(
                    tooltip: AppCopy.current.tryAgain,
                    icon: const Icon(Icons.refresh),
                    onPressed: controller.loadDevicesPerUser,
                  ),
                ),
              ),

            /// 📊 KPIs
            _KpiHeader(clients: controller.clients.list),

            SizedBox(height: AppSpacing.lg),

            /// 🔍 BUSCA
            TextField(
              onChanged: (v) => controller.search.value = v,
              decoration: InputDecoration(
                hintText: AppCopy.current.searchClients,
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            SizedBox(height: AppSpacing.md),

            /// 🎯 FILTROS
            Wrap(
              spacing: 4,
              runSpacing: 8,
              children: [
                _FilterChip(label: AppCopy.current.all, value: 'todos'),
                _FilterChip(label: AppCopy.current.active, value: 'ativos'),
                _FilterChip(label: AppCopy.current.overdue, value: 'vencidos'),
              ],
            ),

            SizedBox(height: AppSpacing.lg),

            if (filtered.isEmpty) AppStateView(icon: Icons.search_off, title: AppCopy.current.noClientsFound),

            /// 📄 LISTA
            ...filtered.map((client) {
              return _ClientCard(
                client: client,
                onTap: () => Get.toNamed(Routes.clientsDetails, arguments: client),
                deviceCountsReady: controller.deviceCountsReady.value,
                onWhats: controller.deviceCountsReady.value ? () => controller.sendWhatsAppReminder(client) : null,
                onRenew: () => _confirmRenew(context, controller, client),
              );
            }),
          ],
        );
      }),
    );
  }

  /// 🔒 MODAL DE CONFIRMAÇÃO
  void _confirmRenew(BuildContext context, ClientsAdminController controller, dynamic client) {
    Get.dialog(
      AlertDialog(
        title: Text(AppCopy.current.confirm),
        content: Text(AppCopy.current.confirmRenewal(client.name)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text(AppCopy.current.cancel)),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.renewContract(client);
            },
            child: Text(AppCopy.current.confirm),
          ),
        ],
      ),
    );
  }
}

class _KpiHeader extends StatelessWidget {
  final List clients;

  const _KpiHeader({required this.clients});

  @override
  Widget build(BuildContext context) {
    final total = clients.length;
    final ativos = clients.where((c) => c.daysToExpire >= 0).length;
    final vencidos = clients.where((c) => c.daysToExpire < 0).length;

    return Row(
      children: [
        Expanded(child: _KpiBox(AppCopy.current.total, total.toString(), StatusTone.info.foreground(context))),
        SizedBox(width: AppSpacing.sm),
        Expanded(child: _KpiBox(AppCopy.current.active, ativos.toString(), StatusTone.success.foreground(context))),
        SizedBox(width: AppSpacing.sm),
        Expanded(child: _KpiBox(AppCopy.current.overdue, vencidos.toString(), StatusTone.danger.foreground(context))),
      ],
    );
  }
}

class _KpiBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiBox(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: color.withValues(alpha: 0.1)),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(label, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;

  const _FilterChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ClientsAdminController>();

    return Obx(() {
      final selected = controller.filter.value == value;

      return Padding(
        padding: EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => controller.filter.value = value),
      );
    });
  }
}

class _ClientCard extends StatelessWidget {
  final dynamic client;
  final VoidCallback onTap;
  final VoidCallback? onWhats;
  final bool deviceCountsReady;
  final VoidCallback onRenew;

  const _ClientCard({
    required this.client,
    required this.onTap,
    required this.onWhats,
    required this.onRenew,
    required this.deviceCountsReady,
  });

  @override
  Widget build(BuildContext context) {
    final days = client.daysToExpire;
    final color =
        (days < 0
                ? StatusTone.danger
                : days <= 5
                ? StatusTone.warning
                : StatusTone.success)
            .foreground(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Theme.of(context).cardColor),
        child: Row(
          children: [
            /// STATUS
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Center(
                child: Text(
                  days == 0 ? AppCopy.current.today : days.toString(),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            SizedBox(width: AppSpacing.md),

            /// INFO
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.name, style: TextStyle(fontWeight: FontWeight.bold)),

                  SizedBox(height: AppSpacing.xs),

                  Text(
                    client.expiresAt != null ? AppCopy.current.dueOn(AppCopy.date(client.expiresAt)) : AppCopy.current.noDueDateAlt,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),

                  SizedBox(height: 2),

                  Text(
                    deviceCountsReady ? AppCopy.current.vehicleCount(client.deviceCount) : AppCopy.current.notAvailable,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),

            /// AÇÕES
            Column(
              children: [
                IconButton(tooltip: AppCopy.current.sendPaymentReminder, onPressed: onWhats, icon: Icon(Icons.message)),
                IconButton(tooltip: AppCopy.current.renew, onPressed: onRenew, icon: Icon(Icons.refresh)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
