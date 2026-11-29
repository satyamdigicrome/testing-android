import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hywork/features/notifications/cubit/notifications_cubit.dart';
import 'package:hywork/features/notifications/screens/notifications_screen.dart';

void openNotifications(BuildContext context) {
  final notifications = context.read<NotificationsCubit>();
  notifications.search('');
  unawaited(notifications.refresh());
  Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
}
