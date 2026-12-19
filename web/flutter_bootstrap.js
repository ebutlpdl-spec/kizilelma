{{flutter_js}}
{{flutter_build_config}}

// Uygulamayı başlat. Tarayıcı WebAssembly (WasmGC) destekliyorsa daha hızlı
// çizen "skwasm" kullanılır, desteklemiyorsa CanvasKit'e düşülür.
_flutter.loader.load({
  onEntrypointLoaded: async function (motorKurucu) {
    const calistirici = await motorKurucu.initializeEngine();
    await calistirici.runApp();
  },
});

// Önbellek (service worker): uygulama dosyalarını telefonda saklar. İkinci
// açılıştan itibaren dosyalar internetten beklenmeden açılır, internet yokken de
// uygulama açılır. Ayrıntı: web/kizilelma_sw.js
if ('serviceWorker' in navigator) {
  window.addEventListener('load', function () {
    navigator.serviceWorker.register('kizilelma_sw.js').catch(function (e) {
      console.warn('Önbellek kurulamadı:', e);
    });
  });
}
