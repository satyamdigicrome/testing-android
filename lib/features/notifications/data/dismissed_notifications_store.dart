import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Notifications removed on this device. The API has no delete route, so the
/// inbox hides these ids after refresh instead of asking the server to drop them.
class DismissedNotificationsStore {
  DismissedNotificationsStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'dismissed_notifications.json';

  Future<({Set<String> ids, int hiddenUnread})> read() async {
    try {
      final file = File(p.join((await _directory()).path, _fileName));
      if (!await file.exists()) return (ids: <String>{}, hiddenUnread: 0);
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return (ids: <String>{}, hiddenUnread: 0);
      final rawIds = decoded['ids'];
      final rawUnread = decoded['hiddenUnread'];
      final ids = <String>{};
      if (rawIds is List) {
        for (final id in rawIds) {
          if (id is String && id.isNotEmpty) ids.add(id);
        }
      }
      final hiddenUnread = rawUnread is int && rawUnread > 0 ? rawUnread : 0;
      return (ids: ids, hiddenUnread: hiddenUnread);
    } catch (_) {
      return (ids: <String>{}, hiddenUnread: 0);
    }
  }

  Future<void> write(Set<String> ids, int hiddenUnread) async {
    final file = File(p.join((await _directory()).path, _fileName));
    await file.writeAsString(
      jsonEncode({
        'ids': ids.toList(),
        'hiddenUnread': hiddenUnread < 0 ? 0 : hiddenUnread,
      }),
    );
  }
}
