import 'dart:io';

class CheckoutUnresolvedStore {
  CheckoutUnresolvedStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'checkout_unresolved.flag';

  Future<bool> read() async {
    try {
      final file = File('${(await _directory()).path}/$_fileName');
      return file.existsSync();
    } catch (_) {
      return false;
    }
  }

  Future<void> write(bool unresolved) async {
    try {
      final file = File('${(await _directory()).path}/$_fileName');
      if (unresolved) {
        await file.writeAsString('1', flush: true);
      } else if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
    }
  }
}
