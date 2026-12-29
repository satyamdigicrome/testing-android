import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/features/cart/domain/backend_cart.dart';
import 'package:hywork/features/orders/cubit/order_detail_state.dart';
import 'package:hywork/features/orders/data/api_orders_repository.dart';
import 'package:hywork/features/orders/data/backend_order_mapper.dart';
import 'package:hywork/features/orders/domain/backend_order.dart';

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(
    this._api, {
    required this.orderId,
    required this.audience,
    required this.isCurrentAccount,
    required this.accountUserId,
  }) : super(const OrderDetailState(loading: true)) {
    if (isCurrentAccount()) {
      unawaited(load());
    } else {
      emit(const OrderDetailState(forbidden: true));
    }
  }

  final ApiOrdersRepository _api;
  final String orderId;
  final OrderDetailAudience audience;
  final bool Function() isCurrentAccount;
  final String? Function() accountUserId;

  int _revision = 0;

  Future<void> load() => _fetch(refreshing: false);

  Future<void> refresh() => _fetch(refreshing: true);

  Future<void> retry() => load();

  /// Loads the order again in the background: nothing on the page changes
  /// while it loads or if it fails.
  Future<void> sync() async {
    final userId = accountUserId();
    if (isClosed ||
        userId == null ||
        !isCurrentAccount() ||
        state.loading ||
        state.refreshing ||
        state.actionPending) {
      return;
    }
    final revision = _revision;
    try {
      final detail = await _api.getOrder(orderId);
      if (isClosed ||
          revision != _revision ||
          !isCurrentAccount() ||
          accountUserId() != userId ||
          !_authorized(detail, userId)) {
        return;
      }
      emit(
        OrderDetailState(order: cartOrderFromDetail(detail), detail: detail),
      );
    } on OrdersApiException {
      // The page keeps the order it has.
    } on FormatException {
      // As above.
    }
  }

  Future<bool> ship({String? trackingCode, String? note}) {
    return _mutate(
      allowed: (detail) =>
          detail.role == BackendOrderRole.seller &&
          detail.actions.canShip &&
          detail.postType == BackendCartListingType.product,
      run: () =>
          _api.shipOrder(orderId, trackingCode: trackingCode, note: note),
    );
  }

  Future<bool> markDelivered({String? note}) {
    return _mutate(
      allowed: (detail) =>
          detail.role == BackendOrderRole.seller &&
          detail.actions.canMarkDelivered,
      run: () => _api.markDelivered(orderId, note: note),
    );
  }

  Future<bool> confirm() {
    return _mutate(
      allowed: (detail) =>
          detail.role == BackendOrderRole.buyer &&
          audience != OrderDetailAudience.seller &&
          detail.actions.canConfirm,
      run: () => _api.confirmOrder(orderId),
    );
  }

  Future<bool> cancel(String reason) {
    return _mutate(
      allowed: (detail) =>
          detail.role == BackendOrderRole.seller && detail.actions.canCancel,
      run: () => _api.cancelOrder(orderId, reason: reason),
    );
  }

  Future<bool> openDispute(String reason, List<File> photos) async {
    if (isClosed ||
        !isCurrentAccount() ||
        state.actionPending ||
        !state.canDispute) {
      return false;
    }
    emit(state.copyWith(actionPending: true, clearActionError: true));
    try {
      final urls = <String>[
        for (final photo in photos.take(ApiOrdersRepository.disputePhotosMax))
          await _api.uploadDisputePhoto(photo),
      ];
      await _api.openDispute(orderId, reason: reason, photos: urls);
    } on OrdersApiException catch (error) {
      if (isClosed) return false;
      emit(state.copyWith(actionPending: false, actionError: error.message));
      if (error.isConflict || error.isNetwork) {
        await refresh();
        return state.disputeId != null;
      }
      return false;
    } on FormatException {
      if (isClosed) return false;
      emit(
        state.copyWith(
          actionPending: false,
          actionError: 'ثبت اختلاف ممکن نشد. دوباره تلاش کنید.',
        ),
      );
      return false;
    }
    if (isClosed) return false;
    emit(state.copyWith(actionPending: false));
    await refresh();
    return true;
  }

  Future<void> _fetch({required bool refreshing}) async {
    if (!isCurrentAccount()) {
      if (!isClosed) emit(const OrderDetailState(forbidden: true));
      return;
    }
    final userId = accountUserId();
    if (userId == null || userId.isEmpty) {
      if (!isClosed) emit(const OrderDetailState(forbidden: true));
      return;
    }

    final revision = ++_revision;
    if (!isClosed) {
      emit(
        state.copyWith(
          loading: !refreshing && state.order == null,
          refreshing: refreshing,
          error: false,
          forbidden: false,
          clearActionError: true,
        ),
      );
    }

    try {
      final detail = await _api.getOrder(orderId);
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      if (accountUserId() != userId) return;

      if (!_authorized(detail, userId)) {
        emit(
          state.copyWith(
            clearOrder: true,
            loading: false,
            refreshing: false,
            forbidden: true,
            error: false,
          ),
        );
        return;
      }

      emit(
        OrderDetailState(
          order: cartOrderFromDetail(detail),
          detail: detail,
          loading: false,
          refreshing: false,
        ),
      );
    } on OrdersApiException catch (error) {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          loading: false,
          refreshing: false,
          forbidden: error.isNotFound || error.isForbidden,
          error: !error.isNotFound && !error.isForbidden,
          clearOrder: state.order == null,
        ),
      );
    } on FormatException {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          loading: false,
          refreshing: false,
          error: true,
          clearOrder: state.order == null,
        ),
      );
    }
  }

  Future<bool> _mutate({
    required bool Function(BackendOrderDetail detail) allowed,
    required Future<BackendOrderDetail> Function() run,
  }) async {
    if (isClosed || !isCurrentAccount() || state.actionPending) return false;
    final userId = accountUserId();
    final detail = state.detail;
    if (userId == null ||
        userId.isEmpty ||
        detail == null ||
        !_authorized(detail, userId) ||
        !allowed(detail)) {
      return false;
    }

    final revision = ++_revision;
    emit(state.copyWith(actionPending: true, clearActionError: true));

    try {
      final updated = await run();
      if (isClosed || revision != _revision || !isCurrentAccount()) {
        return false;
      }
      if (accountUserId() != userId) return false;

      if (!_authorized(updated, userId) || updated.id != orderId) {
        emit(
          state.copyWith(
            actionPending: false,
            forbidden: true,
            clearOrder: true,
          ),
        );
        return false;
      }

      emit(
        OrderDetailState(
          order: cartOrderFromDetail(updated),
          detail: updated,
          loading: false,
          refreshing: false,
        ),
      );
      return true;
    } on OrdersApiException catch (error) {
      if (isClosed || revision != _revision || !isCurrentAccount()) {
        return false;
      }
      if (error.isConflict || error.isNetwork) {
        await _reconcileAfterAmbiguous(userId, revision);
        return false;
      }
      emit(
        state.copyWith(
          actionPending: false,
          actionError: error.message,
          forbidden: error.isForbidden || error.isNotFound,
        ),
      );
      return false;
    } on FormatException {
      if (isClosed || revision != _revision || !isCurrentAccount()) {
        return false;
      }
      await _reconcileAfterAmbiguous(userId, revision);
      return false;
    }
  }

  Future<void> _reconcileAfterAmbiguous(String userId, int revision) async {
    try {
      final detail = await _api.getOrder(orderId);
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      if (accountUserId() != userId) return;
      if (!_authorized(detail, userId)) {
        emit(
          state.copyWith(
            actionPending: false,
            forbidden: true,
            clearOrder: true,
          ),
        );
        return;
      }
      emit(
        OrderDetailState(
          order: cartOrderFromDetail(detail),
          detail: detail,
          loading: false,
          refreshing: false,
        ),
      );
    } on OrdersApiException catch (error) {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          actionPending: false,
          actionError: error.message,
          forbidden: error.isForbidden || error.isNotFound,
          error: !error.isNotFound && !error.isForbidden && state.order == null,
        ),
      );
    } on FormatException {
      if (isClosed || revision != _revision || !isCurrentAccount()) return;
      emit(
        state.copyWith(
          actionPending: false,
          actionError: 'تأیید به‌روزرسانی سفارش ممکن نشد.',
          error: state.order == null,
        ),
      );
    }
  }

  bool _authorized(BackendOrderDetail detail, String userId) {
    if (detail.id != orderId) return false;
    final buyerMatch =
        detail.role == BackendOrderRole.buyer && detail.buyer.id == userId;
    final sellerMatch =
        detail.role == BackendOrderRole.seller && detail.seller.id == userId;
    return switch (audience) {
      OrderDetailAudience.buyer => buyerMatch,
      OrderDetailAudience.seller => sellerMatch,
      OrderDetailAudience.participant => buyerMatch || sellerMatch,
    };
  }
}
