import 'package:flutter/material.dart';
import 'package:hywork/features/orders/presentation/open_seller_order.dart';

/// Opens the seller invoice. Production sales use `GET /orders/{id}`.
Future<void> openProviderInvoice(BuildContext context, String orderId) {
  return openSellerOrder(context, orderId);
}
