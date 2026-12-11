import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Chats removed from this device's inbox.
///
/// Chats are deleted on the server with `DELETE /chats/{id}`; this store also
/// keeps their ids so a list refresh that races the delete cannot bring them
/// back. A later message for the same chat restores it.
class DismissedChatsStore {
  DismissedChatsStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'dismissed_chats.json';
  static const _maxIds = 400;
  static Future<void> _chain = Future<void>.value();

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _chain.then((_) => action());
    _chain = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<({Set<String> ids, Set<String> unreadIds})> read() => _locked(_read);

  /// Adds [unreadById] to the hidden set. The value is whether that chat was
  /// unread, so the inbox badge can drop without a delete route.
  Future<({Set<String> ids, Set<String> unreadIds})> dismiss(
    Map<String, bool> unreadById,
  ) {
    return _locked(() async {
      final current = await _read();
      for (final entry in unreadById.entries) {
        final id = entry.key.trim();
        if (id.isEmpty) continue;
        current.ids.add(id);
        if (entry.value) {
          current.unreadIds.add(id);
        } else {
          current.unreadIds.remove(id);
        }
      }
      _trim(current.ids, current.unreadIds);
      await _write(current.ids, current.unreadIds);
      return current;
    });
  }

  /// Puts [id] back in the inbox. No-op when it was not hidden.
  Future<({Set<String> ids, Set<String> unreadIds})> restore(String id) {
    return _locked(() async {
      final current = await _read();
      final removedId = current.ids.remove(id);
      final removedUnread = current.unreadIds.remove(id);
      if (!removedId && !removedUnread) return current;
      await _write(current.ids, current.unreadIds);
      return current;
    });
  }

  Future<({Set<String> ids, Set<String> unreadIds})> _read() async {
    try {
      final file = File(p.join((await _directory()).path, _fileName));
      if (!await file.exists()) {
        return (ids: <String>{}, unreadIds: <String>{});
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return (ids: <String>{}, unreadIds: <String>{});
      }
      return (
        ids: _idSet(decoded['ids']),
        unreadIds: _idSet(decoded['unreadIds']),
      );
    } catch (_) {
      return (ids: <String>{}, unreadIds: <String>{});
    }
  }

  Future<void> _write(Set<String> ids, Set<String> unreadIds) async {
    final file = File(p.join((await _directory()).path, _fileName));
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode({
        'ids': ids.toList(),
        'unreadIds': unreadIds.where(ids.contains).toList(),
      }),
    );
  }

  Set<String> _idSet(Object? raw) {
    final ids = <String>{};
    if (raw is List) {
      for (final id in raw) {
        if (id is String && id.isNotEmpty) ids.add(id);
      }
    }
    return ids;
  }

  void _trim(Set<String> ids, Set<String> unreadIds) {
    while (ids.length > _maxIds) {
      final oldest = ids.first;
      ids.remove(oldest);
      unreadIds.remove(oldest);
    }
  }
}
