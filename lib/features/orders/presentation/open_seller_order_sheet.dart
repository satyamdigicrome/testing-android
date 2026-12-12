import 'package:flutter/material.dart';
import 'package:hywork/features/orders/presentation/open_order_notification_sheet.dart';

Future<void> openSellerOrderSheet(BuildContext context, String orderId) =>
    openOrderNotificationSheet(context, orderId);
