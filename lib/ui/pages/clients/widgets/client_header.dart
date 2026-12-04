part of '../clients_datails_page.dart';

class _Header extends StatelessWidget {
  final String name;
  final int daysToExpire;
  final String expiresAt;
  final VoidCallback onEdit;
  final VoidCallback onSendClientInfo;
  final VoidCallback onSendBilling;
  final VoidCallback onSendContractOk;
  final VoidCallback onViewOnMap;

  const _Header({
    required this.name,
    required this.daysToExpire,
    required this.expiresAt,
    required this.onEdit,
    required this.onSendClientInfo,
    required this.onSendBilling,
    required this.onSendContractOk,
    required this.onViewOnMap,
  });

  @override
  Widget build(BuildContext context) {
    final color = (daysToExpire < 0 ? StatusTone.danger : (daysToExpire <= 5 ? StatusTone.warning : StatusTone.success)).foreground(
      context,
    );
    final status = daysToExpire < 0
        ? AppCopy.current.daysOverdue(daysToExpire.abs())
        : (daysToExpire == 0 ? AppCopy.current.dueToday : AppCopy.current.daysRemaining(daysToExpire));

    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color.withValues(alpha: 0.18),
            child: Icon(Icons.person, color: color),
          ),
          SizedBox(height: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              SizedBox(height: AppSpacing.xs),
              Text(AppCopy.current.dueOn(expiresAt), style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PopupMenuButton<_ClientAction>(
                tooltip: AppCopy.current.actions,
                icon: Icon(Icons.more_vert),
                onSelected: (action) {
                  switch (action) {
                    case _ClientAction.edit:
                      onEdit();
                      break;
                    case _ClientAction.sendClientInfo:
                      onSendClientInfo();
                      break;
                    case _ClientAction.sendBilling:
                      onSendBilling();
                      break;
                    case _ClientAction.sendContractOk:
                      onSendContractOk();
                      break;
                    case _ClientAction.viewOnMap:
                      onViewOnMap();
                      break;
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: _ClientAction.edit, child: Text(AppCopy.current.edit)),
                  PopupMenuItem(value: _ClientAction.viewOnMap, child: Text(AppCopy.current.viewOnMap)),
                  PopupMenuItem(value: _ClientAction.sendClientInfo, child: Text(AppCopy.current.sendContract)),
                  PopupMenuItem(value: _ClientAction.sendBilling, child: Text(AppCopy.current.sendPaymentReminder)),
                  PopupMenuItem(value: _ClientAction.sendContractOk, child: Text(AppCopy.current.contractUpToDate)),
                ],
              ),
              Text(
                status,
                style: TextStyle(color: color, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
