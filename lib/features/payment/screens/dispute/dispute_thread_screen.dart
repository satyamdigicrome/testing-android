import 'package:flutter/material.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/photo_strings.dart';
import 'package:hywork/core/localization/strings/receipt_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/domain/backend_dispute.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_action_bar.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_attach_button.dart';
import 'package:hywork/features/payment/widgets/dispute/dispute_thumb.dart';
import 'package:hywork/features/chat/widgets/chat_message_bubble/chat_photo.dart';
import 'package:hywork/core/theme/app_theme/app_theme.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_loader/app_loader.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/photo_attachments/photo_attachments.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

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
  final _photos = <PhotoAttachment>[];
  bool _loading = true, _error = false, _sending = false, _picking = false;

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

  Future<void> _addPhotos(DisputeAttachmentSource source) async {
    if (_sending || _picking) return;
    const max = ApiOrdersRepository.disputePhotosMax;
    final remaining = max - _photos.length;
    if (remaining < 1) {
      AppToast.warning(context, PhotoStrings.limit(max));
      return;
    }
    setState(() => _picking = true);
    try {
      final photos = switch (source) {
        DisputeAttachmentSource.image => await pickPhotoAttachments(
          remaining: remaining,
        ),
        DisputeAttachmentSource.file => await pickPhotoFileAttachments(
          remaining: remaining,
        ),
      };
      if (mounted) setState(() => _photos.addAll(photos));
    } catch (_) {
      if (mounted) AppToast.warning(context, PhotoStrings.pickFailed);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (_sending || _picking || (text.isEmpty && _photos.isEmpty)) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    try {
      final photos = await uploadPhotoAttachments(
        _photos,
        widget.api.uploadDisputePhoto,
      );
      final updated = await widget.api.sendDisputeMessage(
        widget.disputeId,
        message: text,
        photos: photos,
      );
      if (!mounted) return;
      _message.clear();
      setState(() {
        _dispute = updated;
        _photos.clear();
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
        titleSpacing: 4,
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text(
            ReceiptStrings.dispute,
            style: AppTextStyles.pageTitle,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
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
          ? const Center(child: AppLoader())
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
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: [
                          _Summary(dispute: dispute),
                          const SizedBox(height: 16),
                          if (dispute.messages.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Text(
                                ReceiptStrings.disputeNoMessages,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  color: Theme.of(context).hintColor,
                                ),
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
                      photos: _photos,
                      sending: _sending,
                      picking: _picking,
                      onSend: _send,
                      onAddPhotos: _addPhotos,
                      onRemovePhoto: (photo) =>
                          setState(() => _photos.remove(photo)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        ReceiptStrings.disputeReplyClosed,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: Theme.of(context).hintColor),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: AppTheme.fieldBorderRadius,
        border: Border.all(color: scheme.outlineVariant, width: .8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _StatusChip(dispute: dispute),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ReceiptStrings.disputeOrder(dispute.order.orderNumber),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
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
              textDirection: typingDirectionOf(dispute.order.title!),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            ReceiptStrings.disputeReason,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.label.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dispute.reason,
            textAlign: TextAlign.right,
            textDirection: typingDirectionOf(dispute.reason),
            style: const TextStyle(height: 1.7),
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
              textDirection: TextDirection.rtl,
              style: AppTextStyles.bodyEmphasis,
            ),
            if (dispute.decisionNote != null)
              Text(
                dispute.decisionNote!,
                textAlign: TextAlign.right,
                textDirection: typingDirectionOf(dispute.decisionNote!),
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
      BackendDisputeStatus.open => (
        ReceiptStrings.disputeOpen,
        AppColors.walletPending,
      ),
      BackendDisputeStatus.waitingForInfo => (
        ReceiptStrings.disputeWaiting,
        AppColors.walletPending,
      ),
      BackendDisputeStatus.resolved => (
        ReceiptStrings.disputeResolved,
        AppColors.walletCredit,
      ),
      null => (dispute.unknownStatus ?? '', scheme.onSurface),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.badgeLabel.copyWith(fontSize: 12),
          ),
          const SizedBox(width: 6),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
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
    final mine = message.isMine;
    final foreground = mine ? scheme.onPrimary : scheme.onSurface;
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: mine ? scheme.primary : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20).copyWith(
              bottomRight: mine ? const Radius.circular(6) : null,
              bottomLeft: mine ? null : const Radius.circular(6),
            ),
          ),
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  name,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.bodyEmphasis.copyWith(
                    fontSize: 13,
                    color: foreground,
                  ),
                ),
                if (message.message.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    message.message,
                    textAlign: TextAlign.right,
                    textDirection: typingDirectionOf(message.message),
                    style: TextStyle(color: foreground, height: 1.6),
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
                  style: TextStyle(
                    fontFamily: AppTextStyles.latinDigitsFontFamily,
                    fontSize: 11,
                    color: mine
                        ? foreground.withValues(alpha: .65)
                        : Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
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
          DisputeThumb(
            size: 72,
            label: ReceiptStrings.image,
            onTap: () => openChatPhoto(context, url),
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Center(child: AppIcon(AppIcons.imageUnavailable)),
            ),
          ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.photos,
    required this.sending,
    required this.picking,
    required this.onSend,
    required this.onAddPhotos,
    required this.onRemovePhoto,
  });

  final TextEditingController controller;
  final List<PhotoAttachment> photos;
  final bool sending;
  final bool picking;
  final VoidCallback onSend;
  final ValueChanged<DisputeAttachmentSource> onAddPhotos;
  final ValueChanged<PhotoAttachment> onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final busy = sending || picking;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DisputeThumbStrip(
                itemCount: photos.length,
                itemBuilder: (context, index, size) {
                  final photo = photos[index];
                  return DisputeThumb(
                    key: ObjectKey(photo),
                    size: size,
                    label: ReceiptStrings.image,
                    onRemove: busy ? null : () => onRemovePhoto(photo),
                    child: Image.file(
                      photo.file!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: AppIcon(AppIcons.imageUnavailable),
                      ),
                    ),
                  );
                },
              ),
            ),
          DisputeActionBar(
            sendLabel: ReceiptStrings.disputeSend,
            onSend: onSend,
            sending: busy,
            attachButton: DisputeAttachButton(
              onSelected: busy ? null : onAddPhotos,
            ),
            child: TypingDirection(
              controller: controller,
              builder: (context, controller, direction) => TextField(
                controller: controller,
                readOnly: sending,
                minLines: 1,
                maxLines: 4,
                maxLength: ApiOrdersRepository.disputeMessageMax,
                textAlign: TextAlign.right,
                textDirection: direction,
                style: AppTextStyles.bodyText,
                decoration: InputDecoration(
                  hintText: ReceiptStrings.disputeMessageHint,
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: AppTextStyles.bodyText.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
                  counterText: '',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                ),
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
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
        ],
      ),
    );
  }
}
