# Kızılelma

YKS'ye hazırlanan öğrenciler için ücretsiz çalışma takip uygulaması. *Yorulmak serbest, durmak yasak. Gayemiz Kızılelma!*

- **Android:** web sürümü, tarayıcıdan ana ekrana eklenir. (APK derlemesi kapalı; Releases'teki son APK güncellenmez.)
- **iPhone:** web sürümü, GitHub Pages'ten; Safari'de Paylaş > Ana Ekrana Ekle.

**Kurulum:** [docs/Kizilelma_Kurulum_Rehberi.pdf](docs/Kizilelma_Kurulum_Rehberi.pdf). Rehber sadece telefonla yapılan adımları anlatır.

## Özellikler

- **Soru kaydı:** TYT/AYT, ders, konu, kaynak, doğru/yanlış/boş, anlık net, yanlış sebepleri.
- **Odak modu:** süre zaman damgasıyla ölçülür. Odaktan çıkış sayılır; ekran kilidi çıkış sayılmaz. Bitince bildirim gelir.
- **Takvim ve görevler:** yapılmayan görev ertesi güne aktarılır. Günlük ve haftalık şablonlar, aylık hedef.
- **Defterler:** Yanlışlar, İyi sorular, Notlar, Önemli bilgiler. Fotoğraf eklenebilir. Yanlışlar 1 → 7 → 30 gün aralıkla tekrara gelir.
- **Takip:** kaynaklar, denemeler (genel ve branş; çözüm sırası ve strateji karşılaştırması), konu takibi, uyku düzeni, istatistik (aylık ısı haritası, haftalık rapor).
- **Seriler:** çalışma ve uyku serisi, ayda 3 dondurma hakkı.
- **Arkadaş odası:** en fazla 20 kişi. Odada görünenler: ölçülen çalışma süresi, seriler, o an çalışıp çalışmadığı. Birlikte seans başlatılabilir. Soru sayıları, netler, notlar ve uyku saatleri hiçbir zaman paylaşılmaz.
- **Çevrimdışı:** her şey önce telefona yazılır, internet olunca Supabase'e senkronlanır. Hesap olmadan da tam çalışır.

## Teknik

| Ne | Nerede |
|---|---|
| Flutter 3.50.3 (Android + web) | `lib/` |
| Tema, sabitler, iş kuralları, YKS sayacı | `lib/core/` |
| Yerel veritabanı (Drift) ve senkronizasyon | `lib/veri/` |
| Ekranlar (her biri kendi klasöründe) | `lib/ozellikler/` |
| Odak takibi, bildirim, platform kanalları | `lib/servisler/` |
| Supabase şeması (RLS, oda fonksiyonları) | `supabase/schema.sql` |
| Şema testleri (PostgreSQL + taklit auth) | `supabase/test/` |
| Otomatik test ve web derlemesi | `.github/workflows/derle.yml` |
| APK imza anahtarı (paroladan üretilir; APK derlemesi şu an kapalı) | `araclar/imza_anahtari.py` |
| Kurulum rehberinin kaynağı | `araclar/rehber/` |

**Gizli değerler depoda tutulmaz.** Aşağıdaki üç değer GitHub Secrets'ta durur:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `IMZA_PAROLASI`

Yerelde çalıştırmak için bu değerleri `env.json` dosyasına yaz. Bu dosya `.gitignore`'da olduğu için depoya girmez.

```sh
flutter pub get
flutter analyze && flutter test
bash supabase/test/calistir.sh          # PostgreSQL gerekir
flutter run -d chrome --dart-define-from-file=env.json
```

Rehberi yeniden üretmek için:

```sh
python3 araclar/rehber/olustur.py && node araclar/rehber/pdf.js
```

Bu komut Playwright gerektirir.

Gelişim durumu ve alınan kararlar `ILERLEME.md` dosyasında. Projenin talimatı `CLAUDE.md` dosyasında.

Yazı tipleri: Inter ve Space Grotesk, ikisi de SIL Open Font License ile (`assets/fonts/`).
