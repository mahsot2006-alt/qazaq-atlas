import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bookmarks and playback positions for one installation of the atlas.
class ReadingLibrary extends ChangeNotifier {
  static const _channel = MethodChannel('qazaq_atlas/reading');
  final _bookmarks = <String>{};
  final _positions = <String, double>{};
  final _changed = <String>{};
  bool _closed = false;
  bool contains(String id) => _bookmarks.contains(id);
  double position(String id) => _positions[id] ?? 0;

  Future<void> restore() async {
    final raw = await _call('read');
    if (_closed || raw is! Map) return;
    for (final entry in raw.entries) {
      final key = entry.key;
      if (key is! String || _changed.contains(key)) continue;
      if (key.startsWith('saved/') && entry.value == true) {
        _bookmarks.add(key.substring(6));
      } else if (key.startsWith('at/') && entry.value is String) {
        final value = double.tryParse(entry.value as String);
        if (value != null && value > 0 && value < 1) {
          _positions[key.substring(3)] = value;
        }
      }
    }
    notifyListeners();
  }

  void toggle(String id) {
    final add = !_bookmarks.remove(id);
    if (add) _bookmarks.add(id);
    _write('saved/$id', add ? true : null);
  }

  void remember(String id, double value) {
    if (_closed) return;
    if (value > 0 && value < 1) {
      _positions[id] = value;
    } else {
      _positions.remove(id);
    }
    _write('at/$id', _positions[id]?.toString());
  }

  void _write(String key, Object? value) {
    _changed.add(key);
    _call('write', {'key': key, 'value': value});
    notifyListeners();
  }

  Future<Object?> _call(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<Object?>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
