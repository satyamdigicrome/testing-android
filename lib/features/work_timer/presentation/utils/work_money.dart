import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/cart/utils/cart_helpers.dart';

/// An amount of the server, which counts in rials, in tomans.
String workMoney(int rial) => cartMoney(tomanHundredthsFromRial(rial));
