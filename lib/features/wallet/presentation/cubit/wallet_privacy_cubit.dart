import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/security/account_storage/account_storage.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:path/path.dart' as p;

/// Whether the wallet hides its amounts. The choice is kept on the device for
/// the signed-in account.
class WalletPrivacyCubit extends Cubit<bool> {
  /// Without a [directory] the choice lasts as long as this cubit.
  WalletPrivacyCubit([this._directory]) : super(false) {
    _load();
  }

  factory WalletPrivacyCubit.of(BuildContext context) {
    final userId = context.read<SessionCubit?>()?.state.userId;
    return WalletPrivacyCubit(
      userId == null || userId.isEmpty
          ? null
          : () => AccountStorage(userId).directory(),
    );
  }

  final Future<Directory> Function()? _directory;

  Future<File?> _file() async {
    final directory = await _directory?.call();
    return directory == null
        ? null
        : File(p.join(directory.path, 'wallet_hidden'));
  }

  Future<void> _load() async {
    try {
      final hidden = await (await _file())?.exists() ?? false;
      if (hidden && !isClosed) emit(true);
    } catch (_) {
      // The amounts stay visible.
    }
  }

  Future<void> toggle() async {
    final hidden = !state;
    emit(hidden);
    try {
      final file = await _file();
      if (file == null) return;
      if (hidden) {
        await file.create(recursive: true);
      } else if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Only the next visit forgets the choice.
    }
  }
}
