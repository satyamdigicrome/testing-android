import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// The messages this account deleted for itself only. The server cannot delete
/// someone else's message, so they are left out on this phone.
class HiddenMessagesStore {
  HiddenMessagesStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'hidden_messages.json';
  static const _maxIds = 2000;
  static Future<void> _chain = Future<void>.value();

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _chain.then((_) => action());
    _chain = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<Set<String>> read() => _locked(_read);

  Future<void> hide(Iterable<String> ids) => _locked(() async {
    final hidden = [...await _read(), ...ids].toSet().toList();
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode(
        hidden.length > _maxIds
            ? hidden.sublist(hidden.length - _maxIds)
            : hidden,
      ),
    );
  });

  Future<File> _file() async =>
      File(p.join((await _directory()).path, _fileName));

  Future<Set<String>> _read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      return decoded is List ? decoded.whereType<String>().toSet() : {};
    } catch (_) {
      return {};
    }
  }
}
