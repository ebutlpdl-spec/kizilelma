# Kızılelma — İlerleme

Her oturumun başında bu dosyadan devam edilir.

## Durum özeti
- Logo: **2 — Optik form** seçildi (19 Aralık 2026). Kaynak dosyalar `assets/logo/`, öneriler `logo_onerileri/`.
- Kullanıcının telefonu: **iPhone** (web sürümünü kullanacak). Android'li arkadaşlar APK kullanacak.
- Depo: Kızılelma için **ayrı yeni depo** açılacak; `dil-hanem` deposuna dokunulmayacak.
  Bu klasör (`kizilelma/`) ayrı bir git deposu (dal: `main`). Henüz GitHub'a gönderilmedi.

## Aşamalar
- [x] Aşama 1 — Proje iskeleti
- [x] Aşama 2 — Çekirdek
- [ ] Aşama 3 — Takip araçları
- [ ] Aşama 4 — Hesap ve senkronizasyon
- [ ] Aşama 5 — Oda
- [ ] Aşama 6 — Kurulum rehberi PDF

## Aşama 1 — bitenler
- Flutter 3.50.3 projesi (`com.kizilelma.kizilelma`), tema (açık/koyu, kızıl/mavi vurgu), Inter + Space Grotesk yazı tipleri (dosya olarak gömülü).
- Uygulama simgeleri flutter_launcher_icons ile: Android uyarlanabilir + tek renk (Android 13), iOS, web (favicon, manifest, maskable). 48/32 px ve yuvarlak maske kontrol edildi.
- Açılış ekranı (logo + Kızılelma + "Her gün biraz daha ileri"), web yüklenirken de aynı açılış.
- Alt menü (Ana sayfa, Takvim, ortada "+", Defterler, Oda), go_router + StatefulShellRoute (sekmeler baştan kurulmaz).
- YKS sayacı (`lib/core/yks_sayaci.dart`, tarihler tek listede).
- GitHub Actions: `.github/workflows/derle.yml` (test → web/Pages, APK/Releases).
- Testler: `test/kurallar_test.dart` (iş kuralları), `test/ekran_test.dart` (ekran testi).

## Aşama 2 — bitenler
- Yerel veritabanı (Drift, `lib/veri/veritabani.dart`): tüm tablolar; her satırda `kirli`/`silindi`/`guncellendi` (senkron için).
- Soru kaydı: TYT/AYT, ders çipleri, konu/kaynak seçici, D/Y/B, anlık net, süre, hata sebepleri; son ders/konu/kaynak hatırlanır; "Kaydet ve yanlışları deftere ekle".
- Odak modu: zaman damgasıyla süre, duraklat/devam/bitir, mola, bitişte bildirim + titreşim (Android kesin alarm), web'de ses + ekranda uyarı, odaktan çıkış kuralı (ekran kilidi sayılmaz), elle süre ekleme, ekran açık kalır (wakelock).
- Ana sayfa: günlük minimum halkası, çalışma ve uyku serisi, dondurma hakları, bugünün görevleri.
- Takvim: gün/hafta/ay görünümü, durum noktaları, görev formu (saat, süre, hatırlatıcı, alarm), otomatik aktarma (açılışta, uygulamaya dönünce, gün değişince).
- Programlarım: günlük şablon (seçilen günler), haftalık program, aylık hedef (odak saati, soru sayısı) ve ilerlemesi.
- Testler: `test/veri_test.dart` (aktarma ve şablon veritabanında).

## Kararlar
- Saat dilimi: Türkiye 2016'dan beri sabit UTC+3; hesaplar sabit +3 ile yapılıyor (`lib/core/zaman.dart`). Bildirim zamanlaması `timezone` paketiyle Europe/Istanbul.
- Bu Flutter sürümünde Material kütüphanesi `material_ui` paketinde (`package:material_ui/material_ui.dart`).
- Supabase paketi "anon key" yerine "publishable key" adını kullanıyor. GitHub Secret adı yine `SUPABASE_ANON_KEY`; Supabase panelindeki "anon" (eski) ya da "publishable" anahtarın ikisi de çalışır.
- APK imzası: telefondan dosya yüklemek zor olduğu için GitHub Secrets'a sadece uzun bir parola (`IMZA_PAROLASI`) konur. `araclar/imza_anahtari.py` bu paroladan her seferinde aynı RSA anahtarını üretir (test edildi: iki çalıştırmada aynı sertifika parmak izi). Parola kaybolursa yeni anahtarla imzalanan APK eskisinin üzerine kurulmaz.
- Web derlemesi `--no-web-resources-cdn --web-content-hash`: CanvasKit dış sunucudan değil uygulamanın içinden yüklenir.
- Web'de yerel veritabanı: Drift (sqlite3.wasm + drift_worker.js `web/` klasöründe). GitHub Pages'te IndexedDB kullanılır.
- Web'de zamanlanmış bildirim yok: sayfa açıkken zamanlayıcı + ses + ekranda uyarı.
- 60 saniyeden kısa odak seansları kaydedilmez (yanlışlıkla başlatılanlar için).
- Seri dondurma hakları çalışma ve uyku serisi için ortak havuz (ayda 3). Önce çalışma serisine kullanılır. Seri 0 iken hak harcanmaz.
- Şablon uygulanırken tarih aralığı seçilir (varsayılan: bugünden haftanın sonuna).
