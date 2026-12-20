library;

export 'web_push_tip.dart';

/// Web bildirimi (Web Push) köprüsü. Android/iPhone uygulamasında hiçbir şey yapmaz.
export 'web_push_yerel.dart' if (dart.library.js_interop) 'web_push_web.dart';
