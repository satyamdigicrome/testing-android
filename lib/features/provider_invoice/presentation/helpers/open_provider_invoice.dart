import 'package:flutter/material.dart';
import 'package:hywork/features/orders/presentation/open_seller_order.dart';

Future<void> openProviderInvoice(BuildContext context, String orderId) {
  return openSellerOrder(context, orderId);
}
