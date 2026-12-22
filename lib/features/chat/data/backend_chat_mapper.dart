import 'package:hywork/features/chat/models/backend_chat.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/chat/models/chat_message.dart';
import 'package:hywork/features/chat/utils/chat_message_labels.dart';

ChatConversation chatConversationFromListItem(BackendChatListItem item) {
  return ChatConversation(
    id: item.id,
    name: _peerDisplayName(item.user),
    username: item.user.username,
    lastMessage: chatMessagePreview(
      item.lastMessage == null
          ? null
          : chatMessageFromBackend(item.lastMessage!),
    ),
    lastMessageAt:
        item.lastMessageAt ??
        item.lastMessage?.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    unreadCount: item.unreadCount,
    avatarAsset: item.user.avatarUrl,
    isBlocked: item.iBlocked,
    peerUserId: item.user.id,
    canSend: item.canSend,
  );
}

ChatConversation chatConversationFromDetail(BackendChatDetail detail) {
  return ChatConversation(
    id: detail.id,
    name: _peerDisplayName(detail.user),
    username: detail.user.username,
    lastMessage: '',
    lastMessageAt:
        detail.lastMessageAt ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    unreadCount: detail.unreadCount,
    avatarAsset: detail.user.avatarUrl,
    isBlocked: detail.iBlocked,
    peerUserId: detail.user.id,
    canSend: detail.canSend,
    cannotSendReason: detail.cannotSendReason,
  );
}

ChatMessage chatMessageFromBackend(BackendChatMessage message) {
  final deleted = message.deleted;
  final deliveryStatus = !deleted && message.isMine && message.readAt != null
      ? ChatDeliveryStatus.read
      : ChatDeliveryStatus.sent;
  return ChatMessage(
    id: message.id,
    conversationId: message.conversationId,
    text: deleted ? '' : (message.text ?? ''),
    sentAt: message.createdAt,
    isMine: message.isMine,
    deliveryStatus: deliveryStatus,
    deleted: deleted,
    type: message.type,
    location: deleted ? null : ChatLocation.fromText(message.text ?? ''),
    imageUrl: deleted ? null : message.imageUrl,
  );
}

List<ChatMessage> chronologicalMessagesFromBackend(
  List<BackendChatMessage> newestFirst,
) {
  final chronological = <ChatMessage>[
    for (final message in newestFirst.reversed) chatMessageFromBackend(message),
  ];
  return List.unmodifiable(chronological);
}

String _peerDisplayName(BackendChatUser user) {
  final name = user.name?.trim() ?? '';
  if (name.isNotEmpty) return name;
  final username = user.username?.trim() ?? '';
  if (username.isNotEmpty) return username;
  return '';
}
