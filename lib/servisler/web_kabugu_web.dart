import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// index.html'deki window.kizilelmaTema(koyu, renk): tarayıcının üst çubuğunun
/// (iPhone'da saat ve pilin olduğu şerit) ve sayfa zemininin rengini uygulamanın
/// temasına eşitler; seçimi bir sonraki açılış ekranı için de saklar.
void temaBildir({required bool koyu, required int zeminRengi}) {
  if (!globalContext.has('kizilelmaTema')) return;
  final hex = '#${(zeminRengi & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  globalContext.callMethod('kizilelmaTema'.toJS, koyu.toJS, hex.toJS);
}

/// index.html'deki açılış ekranını yumuşakça kaldırır.
void uygulamaHazir() {
  if (!globalContext.has('kizilelmaHazir')) return;
  globalContext.callMethod('kizilelmaHazir'.toJS);
}

/// Uygulama takıldı (hata her karede tekrarlıyor): index.html'deki
/// window.kizilelmaTakildi() ekranın üstüne "Yeniden yükle" düğmesi koyar.
void takildiGoster() {
  if (!globalContext.has('kizilelmaTakildi')) return;
  globalContext.callMethod('kizilelmaTakildi'.toJS);
}

/// Sayfa iPhone'da ana ekrana eklenmiş uygulama olarak mı açık
/// (navigator.standalone sadece iOS'ta vardır).
final bool iosAnaEkranUygulamasi =
    (globalContext['navigator'] as JSObject?)?['standalone'].dartify() == true;
