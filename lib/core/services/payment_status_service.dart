import 'package:app_tracking/app/models/client_model.dart';
import 'package:flutter/material.dart';
import 'package:app_tracking/ui/theme/app_colors.dart';

class PaymentStatusService {
  PaymentStatus getStatus(ClientModel client, DateTime now) {
    final expiration = client.expiresAt?.toLocal();
    final dueDate = expiration == null
        ? DateTime(now.year, now.month, now.day)
        : DateTime(expiration.year, expiration.month, expiration.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = dueDate.difference(today).inDays;

    if (diff >= 5) return PaymentStatus.ok;
    if (diff >= 0) return PaymentStatus.nearDue;
    return PaymentStatus.overdue;
  }

  Color statusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.ok:
        return AppColors.success;
      case PaymentStatus.nearDue:
        return AppColors.warning;
      case PaymentStatus.overdue:
        return AppColors.error;
    }
  }
}
