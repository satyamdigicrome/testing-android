import 'package:flutter/material.dart';
import 'package:hywork/features/orders/presentation/open_order_notification_sheet.dart';

/// Order notification entry. Role comes from the order, not a fixed seller sheet.
Future<void> openSellerOrderSheet(BuildContext context, String orderId) =>
    openOrderNotificationSheet(context, orderId);
