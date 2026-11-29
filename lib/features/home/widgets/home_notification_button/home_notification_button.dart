import 'package:flutter/material.dart';
import 'package:hywork/features/notifications/widgets/notifications_button/notifications_button.dart';

class HomeNotificationButton extends StatelessWidget {
  const HomeNotificationButton({
    super.key,
    required this.unreadCount,
    required this.onPressed,
  });
  final int unreadCount;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) =>
      NotificationsButton(unreadCount: unreadCount, onPressed: onPressed);
}
