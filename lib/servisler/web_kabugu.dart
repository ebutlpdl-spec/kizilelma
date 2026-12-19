library;

/// Web sayfasıyla (index.html) konuşan küçük köprü. Android'de hiçbir şey yapmaz.
export 'web_kabugu_yerel.dart'
    if (dart.library.js_interop) 'web_kabugu_web.dart';
