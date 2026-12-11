import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/core/animations/screen_entrance/screen_entrance.dart';
import 'package:hywork/core/constants/app_icons/app_icons.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/chat_strings.dart';
import 'package:hywork/core/network/realtime/realtime_socket_client.dart';
import 'package:hywork/core/security/account_storage/account_storage.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/chat/data/api_chats_repository.dart';
import 'package:hywork/features/chat/data/dismissed_chats_store.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/cubit/chat_inbox_cubit.dart';
import 'package:hywork/features/chat/cubit/chat_unread_cubit.dart';
import 'package:hywork/features/chat/utils/chat_account_scope.dart';
import 'package:hywork/features/chat/utils/push_chat_conversation.dart';
import 'package:hywork/features/chat/widgets/chat_dialogs/chat_delete_dialog.dart';
import 'package:hywork/features/chat/widgets/chat_inbox_header/chat_inbox_header.dart';
import 'package:hywork/features/chat/widgets/chat_inbox_list/chat_inbox_list.dart';
import 'package:hywork/features/chat/widgets/chat_inbox_search/chat_inbox_search.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/shared/widgets/app_icons/app_icon.dart';

class ChatInboxScreen extends StatelessWidget {
  const ChatInboxScreen({super.key, this.onOpenConversation});

  final ValueChanged<ChatConversation>? onOpenConversation;

  @override
  Widget build(BuildContext context) {
    final account = ChatAccountScope.capture(context.read<SessionCubit>());

    final userId = account.currentUserId();
    return BlocProvider(
      create: (_) => ChatInboxCubit(
        context.read<ApiChatsRepository>(),
        isCurrentAccount: account.isCurrent,
        realtime: context.read<RealtimeSocketClient?>(),
        dismissed: userId == null
            ? null
            : DismissedChatsStore(() => AccountStorage(userId).directory()),
      ),
      child: _ChatInboxView(onOpenConversation: onOpenConversation),
    );
  }
}

class _ChatInboxView extends StatefulWidget {
  const _ChatInboxView({required this.onOpenConversation});

  final ValueChanged<ChatConversation>? onOpenConversation;

  @override
  State<_ChatInboxView> createState() => _ChatInboxViewState();
}

class _ChatInboxViewState extends State<_ChatInboxView>
    with WidgetsBindingObserver, RouteAware {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selected = <String>{};
  PageRoute<dynamic>? _route;
  bool _inboxVisible = true;

  void _select(ChatConversation conversation) {
    setState(() => _selected.add(conversation.id));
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
    final confirmed = await showChatDeleteDialog(context, count: ids.length);
    if (!confirmed || !mounted) return;
    final failed = await context.read<ChatInboxCubit>().dismissAll(ids);
    if (!mounted) return;
    if (failed > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(ChatStrings.deleteChatFailed)),
      );
    }
    final unread = context.read<ChatUnreadCubit?>();
    await unread?.syncHidden();
    if (!mounted) return;
    unawaited(unread?.refresh());
    setState(_selected.clear);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      entranceRouteObserver.unsubscribe(this);
      _route = route is PageRoute<dynamic> ? route : null;
      if (_route != null) entranceRouteObserver.subscribe(this, _route!);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    entranceRouteObserver.unsubscribe(this);
    _searchController.dispose();
    super.dispose();
  }

  void _refreshOnFocus() {
    if (!mounted || !_inboxVisible) return;
    final inbox = context.read<ChatInboxCubit>();
    final unread = context.read<ChatUnreadCubit?>();
    if (!inbox.isClosed) inbox.refresh();
    unread?.refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _inboxVisible) {
      _refreshOnFocus();
    }
  }

  @override
  void didPopNext() {
    _inboxVisible = true;
    // Single refresh path when returning from a conversation (replaces a
    // duplicate Navigator.then refresh that used to race this callback).
    _refreshOnFocus();
  }

  @override
  void didPushNext() {
    _inboxVisible = false;
  }

  @override
  void didPush() {
    _inboxVisible = true;
  }

  Future<void> _onConversationTap(ChatConversation conversation) async {
    if (_selected.isNotEmpty) {
      _toggle(conversation.id);
      return;
    }
    await _openConversation(conversation);
  }

  Future<void> _openConversation(ChatConversation conversation) async {
    final selected = conversation.copyWith(unreadCount: 0);

    if (widget.onOpenConversation != null) {
      widget.onOpenConversation!(selected);
      return;
    }

    final inboxCubit = context.read<ChatInboxCubit>();
    final unread = context.read<ChatUnreadCubit?>();

    await pushChatConversation(
      context,
      conversation: selected,
      onMarkedRead: () {
        if (!inboxCubit.isClosed) {
          inboxCubit.markAsRead(conversation.id);
        }
        unread?.applyConversationRead();
        unread?.refresh();
      },
      onLatestMessageChanged: (message) {
        if (inboxCubit.isClosed) return;
        inboxCubit.updateConversationPreview(conversation.id, message);
      },
    );
    // Refresh is handled by didPopNext when the conversation route is popped.
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: PopScope(
        canPop: _selected.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _clearSelection();
        },
        child: Scaffold(
          backgroundColor: colors.surface,
          appBar: ChatInboxHeader(
            toolbarHeight: chatInboxToolbarHeight(context),
          ),
          body: Column(
            children: [
              ChatInboxSearch(controller: _searchController),
              if (_selected.isNotEmpty)
                _ChatSelectionBar(
                  count: _selected.length,
                  onDelete: _deleteSelected,
                  onClose: _clearSelection,
                ),
              Expanded(
                child: ChatInboxList(
                  onOpenConversation: _onConversationTap,
                  onLongPress: _select,
                  selectedIds: _selected,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatSelectionBar extends StatelessWidget {
  const _ChatSelectionBar({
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
                ChatStrings.selectedCount(count),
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
