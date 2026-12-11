import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/domain/backend_dispute.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';

/// Dispute detail and message thread: `GET /disputes/{id}` and
/// `POST /disputes/{id}/messages`. Buyer, seller and admin messages are shown.
class DisputeThreadScreen extends StatefulWidget {
  const DisputeThreadScreen({
    super.key,
    required this.api,
    required this.disputeId,
  });

  final ApiOrdersRepository api;
  final String disputeId;

  @override
  State<DisputeThreadScreen> createState() => _DisputeThreadScreenState();
}

class _DisputeThreadScreenState extends State<DisputeThreadScreen> {
  final _message = TextEditingController();
  BackendDisputeDetail? _dispute;
  bool _loading = true, _error = false, _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _dispute == null;
      _error = false;
    });
    try {
      final dispute = await widget.api.getDispute(widget.disputeId);
      if (!mounted) return;
      setState(() {
        _dispute = dispute;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _dispute == null;
      });
    }
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (_sending || text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    try {
      final updated = await widget.api.sendDisputeMessage(
        widget.disputeId,
        message: text,
      );
      if (!mounted) return;
      _message.clear();
      setState(() {
        _dispute = updated;
        _sending = false;
      });
    } on OrdersApiException catch (error) {
      if (!mounted) return;
      setState(() => _sending = false);
      AppToast.warning(
        context,
        error.isConflict ? ReceiptStrings.disputeClosed : error.message,
      );
      if (error.isConflict) _load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      AppToast.warning(context, ReceiptStrings.disputeSendFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dispute = _dispute;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text(
            ReceiptStrings.dispute,
            style: AppTextStyles.pageTitle,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.back,
            icon: const AppIcon(AppIcons.backRight, size: AppIcons.backSize),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error || dispute == null
          ? _ErrorView(onRetry: _load)
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          _Summary(dispute: dispute),
                          const SizedBox(height: 16),
                          if (dispute.messages.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Text(
                                ReceiptStrings.disputeNoMessages,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.ltr,
                              ),
                            ),
                          for (final message in dispute.messages)
                            _MessageBubble(message: message),
                        ],
                      ),
                    ),
                  ),
                  if (dispute.canReply)
                    _Composer(
                      controller: _message,
                      sending: _sending,
                      onSend: _send,
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        ReceiptStrings.disputeReplyClosed,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.dispute});
  final BackendDisputeDetail dispute;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final decision = switch (dispute.decision) {
      BackendDisputeDecision.complete => ReceiptStrings.disputeDecisionComplete,
      BackendDisputeDecision.cancel => ReceiptStrings.disputeDecisionCancel,
      null => null,
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _StatusChip(dispute: dispute),
              const Spacer(),
              Flexible(
                child: Text(
                  ReceiptStrings.disputeOrder(dispute.order.orderNumber),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.bodyEmphasis,
                ),
              ),
            ],
          ),
          if (dispute.order.title != null) ...[
            const SizedBox(height: 6),
            Text(
              dispute.order.title!,
              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            ReceiptStrings.disputeReason,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
            style: AppTextStyles.bodyEmphasis,
          ),
          const SizedBox(height: 4),
          Text(
            dispute.reason,
            textAlign: TextAlign.right,
            textDirection: TextDirection.ltr,
          ),
          if (dispute.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            _Photos(urls: dispute.photos),
          ],
          if (decision != null) ...[
            const SizedBox(height: 12),
            Text(
              decision,
              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.bodyEmphasis,
            ),
            if (dispute.decisionNote != null)
              Text(
                dispute.decisionNote!,
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
              ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.dispute});
  final BackendDisputeDetail dispute;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (dispute.status) {
      BackendDisputeStatus.open => (ReceiptStrings.disputeOpen, scheme.primary),
      BackendDisputeStatus.waitingForInfo => (
        ReceiptStrings.disputeWaiting,
        scheme.tertiary,
      ),
      BackendDisputeStatus.resolved => (
        ReceiptStrings.disputeResolved,
        scheme.outline,
      ),
      null => (dispute.unknownStatus ?? '', scheme.outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        textDirection: TextDirection.ltr,
        style: TextStyle(color: color, fontSize: 13),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final BackendDisputeMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final admin = message.sender == BackendDisputeSender.admin;
    final name = admin
        ? ReceiptStrings.disputeSupport
        : message.isMine
        ? ReceiptStrings.disputeYou
        : (message.user?.name ??
              message.user?.username ??
              switch (message.sender) {
                BackendDisputeSender.buyer => ReceiptStrings.disputeBuyer,
                BackendDisputeSender.seller => ReceiptStrings.disputeSeller,
                _ => '',
              });
    final background = message.isMine
        ? scheme.primary.withValues(alpha: 0.12)
        : admin
        ? scheme.tertiary.withValues(alpha: 0.12)
        : scheme.surfaceContainerHighest;
    final time = message.createdAt.toLocal();
    final stamp =
        '${time.year}/${time.month.toString().padLeft(2, '0')}/${time.day.toString().padLeft(2, '0')} '
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                name,
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.bodyEmphasis.copyWith(fontSize: 13),
              ),
              if (message.message.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  message.message,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.ltr,
                ),
              ],
              if (message.photos.isNotEmpty) ...[
                const SizedBox(height: 8),
                _Photos(urls: message.photos),
              ],
              const SizedBox(height: 4),
              Text(
                stamp,
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 11, color: scheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.urls});
  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final url in urls)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                width: 80,
                height: 80,
                child: Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      child: Row(
        children: [
          IconButton(
            tooltip: ReceiptStrings.disputeSend,
            onPressed: sending ? null : onSend,
            icon: sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: !sending,
              minLines: 1,
              maxLines: 4,
              maxLength: ApiOrdersRepository.disputeMessageMax,
              textAlign: TextAlign.right,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                hintText: ReceiptStrings.disputeMessageHint,
                counterText: '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            ReceiptStrings.disputeLoadFailed,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
        ],
      ),
    );
  }
}
