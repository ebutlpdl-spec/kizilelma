import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'veritabani.g.dart';

/// Her senkronize tabloda bulunan ortak sütunlar.
/// kirli = sunucuya henüz gönderilmedi.
mixin Ortak on Table {
  TextColumn get id => text()();
  DateTimeColumn get guncellendi => dateTime()();
  BoolColumn get silindi => boolean().withDefault(const Constant(false))();
  BoolColumn get kirli => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SoruKaydi')
class SoruKayitlari extends Table with Ortak {
  DateTimeColumn get tarih => dateTime()();
  TextColumn get gun => text()();
  TextColumn get alan => text()(); // TYT / AYT
  TextColumn get ders => text()();
  TextColumn get konu => text().nullable()();
  TextColumn get kaynakId => text().nullable()();

  /// klasik / maarif (boşsa klasik). Sürüm 2'de eklendi.
  TextColumn get mufredat => text().nullable()();
  IntColumn get sureDk => integer().withDefault(const Constant(0))();
  IntColumn get dogru => integer().withDefault(const Constant(0))();
  IntColumn get yanlis => integer().withDefault(const Constant(0))();
  IntColumn get bos => integer().withDefault(const Constant(0))();
  IntColumn get bilgiEksigi => integer().withDefault(const Constant(0))();
  IntColumn get islemHatasi => integer().withDefault(const Constant(0))();
  IntColumn get dikkat => integer().withDefault(const Constant(0))();
  IntColumn get sureYetmedi => integer().withDefault(const Constant(0))();
}

@DataClassName('OdakSeansi')
class OdakSeanslari extends Table with Ortak {
  DateTimeColumn get baslangic => dateTime()();
  DateTimeColumn get bitis => dateTime()();
  IntColumn get olculenSn => integer()();

  /// Elle eklenen süre: kişisel istatistiğe girer, oda sıralamasına girmez.
  BoolColumn get elle => boolean().withDefault(const Constant(false))();
  TextColumn get ders => text().nullable()();
  TextColumn get gun => text()();
  IntColumn get cikisSayisi => integer().withDefault(const Constant(0))();
}

@DataClassName('Gorev')
class Gorevler extends Table with Ortak {
  TextColumn get baslik => text()();
  TextColumn get ders => text().nullable()();
  TextColumn get tarih => text()(); // gün anahtarı
  IntColumn get saatDk => integer().nullable()(); // günün dakikası
  IntColumn get sureDk => integer().nullable()();
  BoolColumn get hatirlatici => boolean().withDefault(const Constant(false))();
  BoolColumn get alarm => boolean().withDefault(const Constant(false))();
  BoolColumn get yapildi => boolean().withDefault(const Constant(false))();

  /// Otomatik aktarmada görevin ilk tarihi saklanır.
  TextColumn get ilkTarih => text().nullable()();
  TextColumn get sablonId => text().nullable()();

  // Sürüm 3 (takvim): renk, açıklama, kaç dakika önce hatırlatma, tekrar.
  IntColumn get renk => integer().nullable()(); // gorevRenkleri sırası
  TextColumn get notMetni => text().nullable()();
  IntColumn get hatirlatmaDk => integer().nullable()(); // boş = tam saatinde
  TextColumn get tekrar => text().nullable()(); // tekrar kuralı
  TextColumn get tekrarBitis => text().nullable()();
  TextColumn get seriId => text().nullable()(); // aynı tekrarın görevleri

  // Sürüm 4: işaretlenmeyen etkinlik (uyku, okul gibi). Onay kutusu yok,
  // gün durumuna girmez, ertesi güne aktarılmaz.
  BoolColumn get etkinlik => boolean().withDefault(const Constant(false))();

  // Sürüm 8: konu tekrarı görevi (hangi tekrarın kaçıncı adımı).
  TextColumn get konuTekrarId => text().nullable()();
  IntColumn get tekrarAdimi => integer().nullable()();
}

@DataClassName('Sablon')
class Sablonlar extends Table with Ortak {
  TextColumn get ad => text()();
  TextColumn get tur => text()(); // gunluk / haftalik
  /// Günlük şablon için seçilen haftanın günleri: "1,2,3,4,5"
  TextColumn get gunler => text().withDefault(const Constant(''))();

  /// JSON liste: [{"baslik":..., "ders":..., "saatDk":..., "sureDk":..., "gun": 1..7}]
  TextColumn get gorevler => text().withDefault(const Constant('[]'))();
}

@DataClassName('AylikHedef')
class AylikHedefler extends Table with Ortak {
  TextColumn get ay => text()(); // 2026-12
  IntColumn get odakSaat => integer().withDefault(const Constant(0))();
  IntColumn get soruSayisi => integer().withDefault(const Constant(0))();
}

@DataClassName('DefterKaydi')
class DefterKayitlari extends Table with Ortak {
  /// yanlislar / iyi_sorular / notlar / onemli
  TextColumn get defter => text()();
  TextColumn get ders => text().nullable()();
  TextColumn get konu => text().nullable()();

  /// klasik / maarif (boşsa klasik). Sürüm 2'de eklendi.
  TextColumn get mufredat => text().nullable()();
  TextColumn get kaynakId => text().nullable()();

  /// Kaynaktaki yer: "s. 142 / 7" ya da "Deneme 5 · soru 12"
  TextColumn get yer => text().nullable()();
  TextColumn get notMetni => text().nullable()();
  TextColumn get hataTuru => text().nullable()();

  /// İyi sorular: ogretici / zorlayici
  TextColumn get etiket => text().nullable()();
  IntColumn get zorluk => integer().nullable()(); // 1..5
  BoolColumn get fotoVar => boolean().withDefault(const Constant(false))();
  IntColumn get tekrarAsama => integer().withDefault(const Constant(0))();
  TextColumn get tekrarTarihi => text().nullable()();
  DateTimeColumn get olusturuldu => dateTime()();

  /// Sürüm 5: kaydın durduğu klasör (boşsa defterin ana sayfasında).
  TextColumn get klasorId => text().nullable()();
}

/// Sürüm 5: defterlerde iç içe klasörler (bilgisayardaki gibi).
@DataClassName('Klasor')
class Klasorler extends Table with Ortak {
  /// Hangi defterde: yanlislar / iyi_sorular / notlar / onemli
  TextColumn get defter => text()();

  /// Üst klasör (boşsa defterin ana sayfasında).
  TextColumn get ustId => text().nullable()();
  TextColumn get ad => text()();
  DateTimeColumn get olusturuldu => dateTime()();
}

/// Fotoğraflar ayrı tabloda: listeler hızlı kalsın.
/// kirli = buluta henüz yüklenmedi.
@DataClassName('Fotograf')
class Fotograflar extends Table with Ortak {
  BlobColumn get veri => blob().nullable()();
}

@DataClassName('Kaynak')
class Kaynaklar extends Table with Ortak {
  TextColumn get ad => text()();
  TextColumn get ders => text()();
  TextColumn get birim => text()(); // sayfa / test / unite
  IntColumn get toplam => integer().withDefault(const Constant(0))();
  IntColumn get biten => integer().withDefault(const Constant(0))();
}

@DataClassName('Deneme')
class Denemeler extends Table with Ortak {
  TextColumn get tur => text()(); // genel / brans / ozel
  TextColumn get alan => text()(); // TYT / AYT
  TextColumn get gun => text()();
  TextColumn get ad => text().nullable()();
  TextColumn get ders => text().nullable()(); // branş denemesi için
  /// JSON liste: [{"ders":"Türkçe","d":30,"y":5,"b":5}]
  TextColumn get sonuclar => text().withDefault(const Constant('[]'))();

  /// JSON liste: ["Türkçe","Matematik","Fen","Sosyal"]
  TextColumn get cozumSirasi => text().nullable()();

  /// JSON nesne: {"Türkçe": 40, "Matematik": 60}
  TextColumn get sureler => text().nullable()();
  IntColumn get toplamSureDk => integer().nullable()();
  TextColumn get strateji => text().nullable()();

  /// Sürüm 7: denemeye kısa not (özel denemede: hangi sınav, hangi konular).
  TextColumn get notMetni => text().nullable()();
}

/// id = "TYT|Matematik|Problemler"
@DataClassName('KonuDurumu')
class KonuDurumlari extends Table with Ortak {
  IntColumn get durum => integer().withDefault(const Constant(0))();
}

/// Konu tekrarı: bir konunun tekrar planı. Yapılan tekrarlar görevlerden
/// okunur (görev kimliği `kt_<id>_<adım>`).
@DataClassName('KonuTekrari')
class KonuTekrarlari extends Table with Ortak {
  TextColumn get alan => text()();
  TextColumn get ders => text()();
  TextColumn get konu => text()();

  /// Konunun çalışıldığı gün; tekrar günleri buradan sayılır.
  TextColumn get calismaGunu => text()();

  /// Adımlar (JSON): [{"g": gün, "i": "yapılacak iş"}, ...]
  TextColumn get plan => text()();
  IntColumn get sureDk => integer().withDefault(const Constant(30))();
  IntColumn get saatDk => integer().nullable()();
  BoolColumn get hatirlatici => boolean().withDefault(const Constant(false))();
}

@DataClassName('UykuKaydi')
class UykuKayitlari extends Table with Ortak {
  DateTimeColumn get yatis => dateTime()();
  DateTimeColumn get kalkis => dateTime().nullable()();

  /// Kalkılan sabahın günü (uyku serisi bu güne yazılır).
  TextColumn get gece => text().nullable()();
}

/// Sürüm 6: her günün kendi çalışma hedefi. id = gün ("2026-12-20"), böylece
/// iki cihaz aynı güne hedef yazarsa tek kayıt olur (en son yazan kazanır).
@DataClassName('GunlukHedef')
class GunlukHedefler extends Table with Ortak {
  TextColumn get gun => text()();
  IntColumn get hedefDk => integer()();
}

/// Anahtar-değer ayarlar. "_" ile başlayan anahtarlar sadece bu cihazda kalır.
@DataClassName('Ayar')
class Ayarlar extends Table {
  TextColumn get anahtar => text()();
  TextColumn get deger => text()();
  DateTimeColumn get guncellendi => dateTime()();
  BoolColumn get kirli => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {anahtar};
}

@DriftDatabase(
  tables: [
    SoruKayitlari,
    OdakSeanslari,
    Gorevler,
    Sablonlar,
    AylikHedefler,
    DefterKayitlari,
    Klasorler,
    Fotograflar,
    Kaynaklar,
    Denemeler,
    KonuDurumlari,
    UykuKayitlari,
    GunlukHedefler,
    KonuTekrarlari,
    Ayarlar,
  ],
)
class Veritabani extends _$Veritabani {
  Veritabani(super.e);

  /// Telefonda dosya, web'de tarayıcı deposu (OPFS / IndexedDB).
  factory Veritabani.ac() => Veritabani(
    driftDatabase(
      name: 'kizilelma',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  // 1: ilk sürüm. 2: soru ve defter kayıtlarına "mufredat" sütunu.
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX soru_gun ON soru_kayitlari (gun)');
      await customStatement('CREATE INDEX odak_gun ON odak_seanslari (gun)');
      await customStatement('CREATE INDEX gorev_tarih ON gorevler (tarih)');
      await customStatement('CREATE INDEX gorev_seri ON gorevler (seri_id)');
      await customStatement(
        'CREATE INDEX defter_tur ON defter_kayitlari (defter)',
      );
    },
    onUpgrade: (m, eski, yeni) async {
      // Eski kayıtlar silinmez; yeni sütun boş (klasik) olarak eklenir.
      if (eski < 2) {
        await m.addColumn(soruKayitlari, soruKayitlari.mufredat);
        await m.addColumn(defterKayitlari, defterKayitlari.mufredat);
      }
      if (eski < 3) {
        for (final c in [
          gorevler.renk,
          gorevler.notMetni,
          gorevler.hatirlatmaDk,
          gorevler.tekrar,
          gorevler.tekrarBitis,
          gorevler.seriId,
        ]) {
          await m.addColumn(gorevler, c);
        }
        await customStatement(
          'CREATE INDEX IF NOT EXISTS gorev_seri ON gorevler (seri_id)',
        );
      }
      if (eski < 4) {
        await m.addColumn(gorevler, gorevler.etkinlik);
      }
      if (eski < 5) {
        await m.createTable(klasorler);
        await m.addColumn(defterKayitlari, defterKayitlari.klasorId);
      }
      if (eski < 6) {
        await m.createTable(gunlukHedefler);
      }
      if (eski < 7) {
        await m.addColumn(denemeler, denemeler.notMetni);
      }
      if (eski < 8) {
        await m.createTable(konuTekrarlari);
        await m.addColumn(gorevler, gorevler.konuTekrarId);
        await m.addColumn(gorevler, gorevler.tekrarAdimi);
      }
    },
  );
}
