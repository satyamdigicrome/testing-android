import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/cart_strings.dart';
import 'package:hywork/core/localization/strings/payment_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/payment/cubit/payment_selection_cubit.dart';
import 'package:hywork/features/payment/models/payment_details.dart';
import 'package:hywork/features/payment/models/payment_method.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_buyer.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_card.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_items.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_notice.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_seller.dart';
import 'package:hywork/features/payment/widgets/invoice/invoice_summary.dart';
import 'package:hywork/features/payment/widgets/payment/payment_actions.dart';
import 'package:hywork/features/payment/widgets/payment/payment_methods.dart';
import 'package:hywork/shared/widgets/app_header_title/app_header_title.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.details,
    this.initialMethod = PaymentMethod.mellat,
    this.onMethodChanged,
    this.onConfirm,
    this.methods,
    this.confirmLabel = PaymentStrings.payment,
    this.showEscrow = true,
  });
  final PaymentDetails details;
  final PaymentMethod initialMethod;
  final ValueChanged<PaymentMethod>? onMethodChanged;
  final Future<String?> Function()? onConfirm;

  final List<PaymentMethod>? methods;
  final String confirmLabel;
  final bool showEscrow;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final _payment = PaymentSelectionCubit(widget.initialMethod);
  bool _paying = false;

  Future<void> _pay() async {
    if (_paying || widget.onConfirm == null) return;
    setState(() => _paying = true);
    try {
      final orderId = await widget.onConfirm!();
      if (mounted && orderId != null) Navigator.of(context).pop(orderId);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  void dispose() {
    _payment.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PaymentSelectionCubit, PaymentMethod>(
        bloc: _payment,
        builder: (context, method) => Localizations.override(
          context: context,
          locale: const Locale('en'),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ScreenEntrance(
              child: Scaffold(
                appBar: AppBar(
                  automaticallyImplyLeading: false,
                  titleSpacing: AppHeaderTitle.spacing,
                  title: AppHeaderTitle(
                    buttons: [
                      PopupMenuButton<String>(
                        tooltip: AppStrings.moreOptions,
                        icon: const AppIcon(AppIcons.more, size: 20),
                        onSelected: (_) => Navigator.of(context).pop(),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text(
                              PaymentStrings.editInformation,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                        ],
                      ),
                    ],
                    title: const Text(
                      PaymentStrings.checkout,
                      style: AppTextStyles.screenTitle,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  centerTitle: false,
                  actions: [
                    IconButton(
                      tooltip: AppStrings.back,
                      icon: const AppIcon(
                        AppIcons.backRight,
                        size: AppIcons.backSize,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                body: SafeArea(
                  top: false,
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: SingleChildScrollView(
                        // The invoice's cards, so checkout and the invoice
                        // look the same.
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.details.items.isNotEmpty) ...[
                              InvoiceItems(items: widget.details.items),
                              const SizedBox(height: 24),
                            ],
                            InvoiceSeller.ofItems(widget.details.items),
                            InvoiceBuyer(details: widget.details),
                            InvoiceSummary(details: widget.details),
                            const SizedBox(height: 24),
                            InvoiceSection(
                              title: PaymentStrings.paymentMethod,
                              child: PaymentMethods(
                                selected: method,
                                methods: widget.methods,
                                labelBuilder: (method) => method.label,
                                onSelected: (selected) {
                                  _payment.select(selected);
                                  widget.onMethodChanged?.call(selected);
                                },
                              ),
                            ),
                            if (widget.showEscrow) ...[
                              const SizedBox(height: 14),
                              const InvoiceNotice(
                                icon: AppIcons.shield,
                                title: PaymentStrings.buyerEscrowSecurity,
                                message: CartStrings.escrowHelp,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: PaymentActions(
                        onConfirm: widget.onConfirm == null ? null : _pay,
                        isProcessing: _paying,
                        confirmLabel: widget.confirmLabel,
                        total: widget.details.total,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
