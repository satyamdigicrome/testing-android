import 'package:flutter/material.dart';
import 'package:hywork/features/chat/models/chat_conversation.dart';
import 'package:hywork/features/profile/presentation/pages/seller_profile_screen.dart';

/// Opens the other person's profile, or returns null when the chat does not
/// know their username.
VoidCallback? chatProfileOpener(
  BuildContext context,
  ChatConversation conversation,
) {
  final username = conversation.username?.trim() ?? '';
  if (username.isEmpty) return null;
  return () => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => SellerProfileScreen(
        username: username,
        expectedUserId: conversation.peerUserId,
      ),
    ),
  );
}
