import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/notification_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';
import 'package:hywork/shared/widgets/app_toast/app_toast.dart';
import 'package:hywork/shared/widgets/skeleton/app_shimmer.dart';
import 'package:hywork/shared/widgets/skeleton/list_tile_skeleton.dart';

import 'package:hywork/features/notifications/cubit/notifications_cubit.dart';
import 'package:hywork/features/notifications/utils/open_notification_target.dart';
import 'package:hywork/features/notifications/widgets/notification_delete_dialog.dart';
import 'package:hywork/features/notifications/widgets/notification_header/notification_header.dart';
import 'package:hywork/features/notifications/widgets/notification_list/notification_list.dart';
import 'package:hywork/features/notifications/widgets/notification_search_field/notification_search_field.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with WidgetsBindingObserver {
  final Set<String> _selected = <String>{};

  void _select(String id) {
    setState(() => _selected.add(id));
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  void _clearSelection() {
    if (_selected.isEmpty) return;
    setState(_selected.clear);
  }

  Future<void> _deleteSelected() async {
    final ids = Set<String>.from(_selected);
    if (ids.isEmpty || !mounted) return;
    final confirmed = await showNotificationDeleteDialog(
      context,
      count: ids.length,
    );
    if (!confirmed || !mounted) return;
    await context.read<NotificationsCubit>().dismissAll(ids);
    if (!mounted) return;
    setState(_selected.clear);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifications = context.read<NotificationsCubit>();
      unawaited(notifications.refresh());
      unawaited(notifications.refreshUnreadCount());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final notifications = context.read<NotificationsCubit>();
      unawaited(notifications.refresh());
      unawaited(notifications.refreshUnreadCount());
    }
  }

  @override
  Widget build(BuildContext context) => ScreenEntrance(
    child: PopScope(
      canPop: _selected.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clearSelection();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: BlocListener<NotificationsCubit, NotificationsState>(
                listenWhen: (previous, current) =>
                    previous.actionError != current.actionError &&
                    current.actionError != null,
                listener: (context, state) {
                  if (state.actionError != null) {
                    AppToast.error(context, state.actionError!);
                  }
                },
                child: BlocBuilder<NotificationsCubit, NotificationsState>(
                  builder: (context, state) {
                    final notifications = context.read<NotificationsCubit>();
                    final loading = state.loading && state.items.isEmpty;
                    return Column(
                      children: [
                        const NotificationHeader(),
                        NotificationSearchField(
                          query: state.query,
                          onChanged: notifications.search,
                        ),
                        if (_selected.isNotEmpty)
                          _NotificationSelectionBar(
                            count: _selected.length,
                            onDelete: _deleteSelected,
                            onClose: _clearSelection,
                          ),
                        Expanded(
                          child: loading
                              ? AppShimmer(
                                  child: ListView.builder(
                                    itemCount: 6,
                                    itemBuilder: (_, index) =>
                                        const ListTileSkeleton(animated: false),
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: notifications.refresh,
                                  child: NotificationListener<ScrollNotification>(
                                    onNotification: (notification) {
                                      if (notification.metrics.axis ==
                                              Axis.vertical &&
                                          notification.metrics.extentAfter <
                                              400 &&
                                          state.hasMore &&
                                          !state.loadingMore &&
                                          state.error == null) {
                                        notifications.loadMore();
                                      }
                                      return false;
                                    },
                                    child:
                                        state.error != null &&
                                            state.items.isEmpty
                                        ? ListView(
                                            physics:
                                                const AlwaysScrollableScrollPhysics(),
                                            padding: const EdgeInsets.all(24),
                                            children: [
                                              const SizedBox(height: 80),
                                              Text(
                                                state.error!,
                                                textDirection:
                                                    typingDirectionOf(
                                                      state.error!,
                                                    ),
                                                textAlign: TextAlign.center,
                                              ),
                                              const SizedBox(height: 16),
                                              TextButton(
                                                onPressed: notifications.retry,
                                                child: const Text(
                                                  AppStrings.retry,
                                                ),
                                              ),
                                            ],
                                          )
                                        : NotificationList(
                                            items: state.visibleItems,
                                            searching: state.query
                                                .trim()
                                                .isNotEmpty,
                                            leading: kDebugMode &&
                                                    state.items.isEmpty &&
                                                    state.query.trim().isEmpty
                                                ? const [_NotificationPreview()]
                                                : const [],
                                            selectedIds: _selected,
                                            onRead: (id) async {
                                              if (_selected.isNotEmpty) {
                                                _toggle(id);
                                                return;
                                              }
                                              final match = state.items
                                                  .where(
                                                    (entry) => entry.id == id,
                                                  )
                                                  .firstOrNull;
                                              if (match == null) return;
                                              await notifications.markRead(id);
                                              if (!context.mounted) return;
                                              await openNotificationTarget(
                                                context,
                                                match,
                                              );
                                            },
                                            onLongPress: _select,
                                          ),
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _NotificationPreview extends StatelessWidget {
  const _NotificationPreview();

  static const _samples = [
    ('مریم رضایی', 'پست شما را پسندید', 'اکنون', AppIcons.heartFilled),
    ('علی احمدی', 'شروع به دنبال کردن شما کرد', '۱ ساعت پیش', AppIcons.personOutline),
    ('سارا محمدی', 'به پست شما نظر داد', 'دیروز', AppIcons.postComment),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Text(
                  'نمونه نمایشی',
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.smallPrintMedium.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final sample in _samples)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${sample.$1} ${sample.$2} · ${sample.$3}',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.notificationBody,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.surfaceContainerHighest,
                    child: AppIcon(sample.$4, size: 20),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationSelectionBar extends StatelessWidget {
  const _NotificationSelectionBar({
    required this.count,
    required this.onDelete,
    required this.onClose,
  });

  final int count;
  final VoidCallback onDelete;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
        child: Row(
          children: [
            IconButton(
              tooltip: AppStrings.cancel,
              onPressed: onClose,
              icon: const AppIcon(AppIcons.close, size: 22),
            ),
            Expanded(
              child: Text(
                NotificationStrings.selectedCount(count),
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: AppTextStyles.bodyBold,
              ),
            ),
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: onDelete,
              icon: const AppIcon(AppIcons.trash, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
