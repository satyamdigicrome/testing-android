import 'package:hywork/features/notifications/models/backend_notification.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

BackendOrderRole? roleFromOrderNotification(BackendNotification notification) {
  final raw = notification.data['role'];
  if (raw is! String) return null;
  return switch (raw.trim()) {
    'buyer' => BackendOrderRole.buyer,
    'seller' => BackendOrderRole.seller,
    _ => null,
  };
}

bool orderNotificationRefreshesSales(BackendNotification notification) =>
    roleFromOrderNotification(notification) != BackendOrderRole.buyer;

bool orderNotificationRefreshesHistory(BackendNotification notification) =>
    roleFromOrderNotification(notification) != BackendOrderRole.seller;
