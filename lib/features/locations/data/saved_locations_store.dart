import 'dart:convert';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/security/account_storage/account_storage.dart';
import 'package:hywork/features/locations/cubit/locations_cubit.dart';
import 'package:hywork/features/login/cubit/session_cubit.dart';
import 'package:hywork/shared/models/post/post_attributes.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/widgets.dart';

/// The signed-in account's saved locations, kept in a file on the device.
///
/// The server has no address book, so this is the only copy.
class SavedLocationsStore {
  SavedLocationsStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'saved_locations.json';

  /// The store for the signed-in account, or null when nobody is signed in.
  static SavedLocationsStore? of(BuildContext context) {
    final session = context.read<SessionCubit?>()?.state;
    final userId = session?.userId;
    if (session?.status != SessionStatus.authenticated || userId == null) {
      return null;
    }
    return SavedLocationsStore(() => AccountStorage(userId).directory());
  }

  Future<File> _file() async =>
      File(p.join((await _directory()).path, _fileName));

  /// The saved list, or null when nothing has been saved yet.
  Future<List<SavedLocation>?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return null;
      return [
        for (final item in decoded)
          if (item case {'label': final String label} when label.isNotEmpty)
            SavedLocation(label, switch (item['address']) {
              final Map<String, dynamic> address
                  when address['address'] is String =>
                PostAddress.fromJson(address),
              _ => null,
            }),
      ];
    } catch (_) {
      return null;
    }
  }

  Future<void> write(List<SavedLocation> locations) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode([
        for (final location in locations)
          {'label': location.label, 'address': location.address?.toJson()},
      ]),
    );
  }

  /// The saved spots that have an address, for address pickers.
  Future<List<PostAddress>> addresses() async => [
    for (final location in await read() ?? const <SavedLocation>[])
      if (location.address case final address?
          when address.address.trim().isNotEmpty)
        address,
  ];
}
