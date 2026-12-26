import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/kurallar/konu_tekrari.dart';
import '../../core/zaman.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../konular/konular_ekrani.dart' show konuAnahtari;

/// Ayarlardaki genel tekrar planı (bütün konular için başlangıç planı).
final varsayilanPlanProvider = Provider<List<TekrarAdimi>>(
  (ref) => planOku(
    ref.watch(
      ayarProvider.select((a) => a.metin(AyarAnahtari.konuTekrarPlani)),
    ),
  ),
);

/// Tekrardaki konular (silinmemiş).
final konuTekrarlariProvider = StreamProvider<List<KonuTekrari>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.konuTekrarlari)
        ..where((t) => t.silindi.equals(false))
        ..orderBy([(t) => OrderingTerm(expression: t.konu)]))
      .watch();
});

/// Konu tekrarı görevleri (silinenler de; atlanan adımları bilmek için).
final tekrarGorevleriProvider = StreamProvider<List<Gorev>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(
    db.gorevler,
  )..where((t) => t.konuTekrarId.isNotNull())).watch();
});

/// Bir konunun tekrar özeti (ekranlar için).
class TekrarOzeti {
  const TekrarOzeti({
    required this.tekrar,
    required this.plan,
    required this.durum,
    required this.gorevler,
  });
  final KonuTekrari tekrar;
  final List<TekrarAdimi> plan;
  final TekrarDurumu durum;

  /// Adım → görev (varsa).
  final Map<int, Gorev> gorevler;

  /// Adımın günü: yapıldıysa yapıldığı gün, sıradakiyse görevin günü,
  /// sonrakilerse tahmini gün.
  String adimGunuTahmini(int adim) {
    if (adim < durum.yapilan) return durum.yapilanGunler[adim];
    final k = durum.siradaki;
    if (k == null) return durum.yapilanGunler.last;
    var gun = durum.siradakiGun!;
    for (var i = k + 1; i <= adim; i++) {
      gun = gunEkle(gun, plan[i].gun - plan[i - 1].gun);
    }
    return gun;
  }
}

/// Adımın görevi silinip yapıldı işaretliyse adım atlanmıştır.
bool adimAtlandi(Gorev? g) => g != null && g.silindi && g.yapildi;

/// Konu anahtarı → tekrar özeti.
final tekrarOzetleriProvider = Provider<Map<String, TekrarOzeti>>((ref) {
  final tekrarlar = ref.watch(konuTekrarlariProvider).value ?? const [];
  final gorevler = ref.watch(tekrarGorevleriProvider).value ?? const [];
  final bugun = ref.watch(bugunProvider);
  final varsayilan = ref.watch(varsayilanPlanProvider);
  final gruplu = _gorevleriGrupla(gorevler);
  final sonuc = <String, TekrarOzeti>{};
  for (final t in _tekiller(tekrarlar).$1) {
    final plan = planOku(t.plan, yedek: varsayilan);
    final g = gruplu[t.id] ?? const {};
    sonuc[konuAnahtari(t.alan, t.ders, t.konu)] = TekrarOzeti(
      tekrar: t,
      plan: plan,
      durum: tekrarDurumu(
        calismaGunu: t.calismaGunu,
        plan: plan,
        gorevler: _durumlar(g),
        bugun: bugun,
      ),
      gorevler: g,
    );
  }
  return sonuc;
});

/// Görevleri tekrar ve adıma göre gruplar. Sadece kimliği kurala uyanlar
/// sayılır (ör. kopyalanmış bir görev tekrarın adımı sayılmaz).
Map<String, Map<int, Gorev>> _gorevleriGrupla(Iterable<Gorev> l) {
  final m = <String, Map<int, Gorev>>{};
  for (final g in l) {
    final t = g.konuTekrarId;
    final a = g.tekrarAdimi;
    if (t == null || a == null || g.id != tekrarGorevId(t, a)) continue;
    (m[t] ??= {})[a] = g;
  }
  return m;
}

Map<int, TekrarGorevi> _durumlar(Map<int, Gorev> g) => {
  for (final e in g.entries)
    e.key: TekrarGorevi(
      adim: e.key,
      tarih: e.value.tarih,
      yapildi: e.value.yapildi,
      silindi: e.value.silindi,
    ),
};

/// Aynı konu iki telefonda ayrı ayrı tekrara eklendiyse kimliği küçük olan
/// kalır (iki telefonda da aynı sonuç). Dönen: (kalanlar, fazlalar).
(List<KonuTekrari>, List<KonuTekrari>) _tekiller(Iterable<KonuTekrari> l) {
  final secilen = <String, KonuTekrari>{};
  final fazla = <KonuTekrari>[];
  for (final t in l.where((t) => !t.silindi)) {
    final k = konuAnahtari(t.alan, t.ders, t.konu);
    final o = secilen[k];
    if (o == null) {
      secilen[k] = t;
    } else if (t.id.compareTo(o.id) < 0) {
      secilen[k] = t;
      fazla.add(o);
    } else {
      fazla.add(t);
    }
  }
  return (secilen.values.toList(), fazla);
}

/// Aynı anda iki uzlaştırma çalışmasın diye sıra.
final _sira = Expando<Future<void>>();

extension KonuTekrarIslemleri on Veritabani {
  String get _bugun => gunAnahtari(simdi());

  Future<List<TekrarAdimi>> varsayilanTekrarPlani() async =>
      planOku(await ayarOku(AyarAnahtari.konuTekrarPlani));

  /// Konuyu tekrara ekler (zaten varsa onu döndürür). Görevi hemen yazılır.
  Future<String> konuTekrarEkle({
    required String alan,
    required String ders,
    required String konu,
    String? calismaGunu,
    String? bugun,
  }) async {
    final mevcut =
        await (select(konuTekrarlari)..where(
              (t) =>
                  t.silindi.equals(false) &
                  t.alan.equals(alan) &
                  t.ders.equals(ders) &
                  t.konu.equals(konu),
            ))
            .get();
    if (mevcut.isNotEmpty) return mevcut.first.id;
    final id = yeniId();
    final b = bugun ?? _bugun;
    await into(konuTekrarlari).insert(
      KonuTekrarlariCompanion.insert(
        id: id,
        guncellendi: simdi(),
        alan: alan,
        ders: ders,
        konu: konu,
        calismaGunu: calismaGunu ?? b,
        plan: planYaz(await varsayilanTekrarPlani()),
      ),
    );
    await tekrarlariUzlastir(bugun: b, sadece: id);
    return id;
  }

  /// Tekrarın planını ya da görev ayarlarını değiştirir; bekleyen görev de
  /// yeni plana göre güncellenir.
  Future<void> konuTekrarGuncelle(
    String id, {
    String? calismaGunu,
    List<TekrarAdimi>? plan,
    int? sureDk,
    Value<int?> saatDk = const Value.absent(),
    bool? hatirlatici,
    String? bugun,
  }) async {
    await (update(konuTekrarlari)..where((t) => t.id.equals(id))).write(
      KonuTekrarlariCompanion(
        calismaGunu: calismaGunu == null
            ? const Value.absent()
            : Value(calismaGunu),
        plan: plan == null ? const Value.absent() : Value(planYaz(plan)),
        sureDk: sureDk == null ? const Value.absent() : Value(sureDk),
        saatDk: saatDk,
        hatirlatici: hatirlatici == null
            ? const Value.absent()
            : Value(hatirlatici),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    await tekrarlariUzlastir(bugun: bugun, sadece: id, planDegisti: true);
  }

  /// Konuyu tekrardan çıkarır; bekleyen görevi silinir, yapılanlar kalır.
  Future<void> konuTekrarSil(String id, {String? bugun}) async {
    await (update(konuTekrarlari)..where((t) => t.id.equals(id))).write(
      KonuTekrarlariCompanion(
        silindi: const Value(true),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    await tekrarlariUzlastir(bugun: bugun, sadece: id);
  }

  /// Genel planı kaydeder; [hepsine] ise tekrardaki bütün konulara da uygular.
  Future<void> varsayilanPlanKaydet(
    List<TekrarAdimi> plan, {
    bool hepsine = false,
    String? bugun,
  }) async {
    await ayarYaz(AyarAnahtari.konuTekrarPlani, planYaz(plan));
    if (!hepsine) return;
    await (update(konuTekrarlari)..where((t) => t.silindi.equals(false))).write(
      KonuTekrarlariCompanion(
        plan: Value(planYaz(plan)),
        guncellendi: Value(simdi()),
        kirli: const Value(true),
      ),
    );
    await tekrarlariUzlastir(bugun: bugun, planDegisti: true);
  }

  /// Tekrar planlarıyla görevleri karşılaştırır: sıradaki adımın görevi yoksa
  /// yazar, artık gerekmeyen bekleyen görevleri siler. Değişiklik yoksa hiçbir
  /// şey yazmaz (tekrar tekrar çağrılabilir). [planDegisti] ise bekleyen
  /// görevin günü, başlığı ve notu da plana göre güncellenir.
  Future<void> tekrarlariUzlastir({
    String? bugun,
    String? sadece,
    bool planDegisti = false,
  }) {
    final once = _sira[this] ?? Future<void>.value();
    final is_ = once.then(
      (_) => _uzlastir(bugun ?? _bugun, sadece, planDegisti),
    );
    _sira[this] = is_.catchError((_) {});
    return is_;
  }

  Future<void> _uzlastir(String bugun, String? sadece, bool planDegisti) async {
    final tum = await select(konuTekrarlari).get();
    final (kalanlar, fazlalar) = _tekiller(tum);
    final an = simdi();
    // Uygulamanın kendi yazdıkları, dayandıkları kaydın bir saniye sonrasını
    // alır ("şimdi"yi değil): bilgisi eski kalmış bir cihaz diğerinde yapılan
    // işaretleri ezmesin.
    DateTime sonrasi(Iterable<DateTime> l) => l
        .reduce((a, b) => a.isAfter(b) ? a : b)
        .add(const Duration(seconds: 1));
    for (final f in fazlalar) {
      await (update(konuTekrarlari)..where((t) => t.id.equals(f.id))).write(
        KonuTekrarlariCompanion(
          silindi: const Value(true),
          guncellendi: Value(sonrasi([f.guncellendi])),
          kirli: const Value(true),
        ),
      );
    }
    final aktifIdler = {for (final t in kalanlar) t.id};
    final gorevListe = await (select(
      gorevler,
    )..where((t) => t.konuTekrarId.isNotNull())).get();
    final gruplu = _gorevleriGrupla(gorevListe);
    final varsayilan = await varsayilanTekrarPlani();
    final yazilacak = <GorevlerCompanion>[];
    final silinecek = <(Gorev, DateTime)>[];
    final guncellenecek = <(Gorev, GorevlerCompanion)>[];
    for (final t in tum) {
      if (sadece != null && t.id != sadece && !fazlalar.contains(t)) continue;
      final g = gruplu[t.id] ?? const <int, Gorev>{};
      final aktif = aktifIdler.contains(t.id);
      if (!aktif && !g.values.any((x) => !x.silindi && !x.yapildi)) continue;
      final plan = planOku(t.plan, yedek: varsayilan);
      final durum = tekrarDurumu(
        calismaGunu: t.calismaGunu,
        plan: plan,
        gorevler: _durumlar(g),
        bugun: bugun,
        aktif: aktif,
      );
      final otomatik = sonrasi([
        t.guncellendi,
        for (final x in g.values) x.guncellendi,
      ]);
      for (final a in durum.silinecek) {
        silinecek.add((g[a]!, otomatik));
      }
      final o = durum.olusturulacak;
      if (o != null) {
        final (adim, gun, ilk) = o;
        yazilacak.add(
          _gorevTaslagi(
            t,
            plan,
            adim,
            gun,
            ilk,
          ).copyWith(guncellendi: Value(otomatik)),
        );
      } else if (planDegisti && durum.siradaki != null) {
        final k = durum.siradaki!;
        final mevcut = g[k]!;
        final yeniGun = siradakiPlanGunu(
          calismaGunu: t.calismaGunu,
          plan: plan,
          durum: durum,
          bugun: bugun,
        )!;
        final taslak = _gorevTaslagi(t, plan, k, yeniGun, null);
        final degisti =
            mevcut.tarih != yeniGun ||
            mevcut.baslik != taslak.baslik.value ||
            mevcut.notMetni != taslak.notMetni.value ||
            mevcut.sureDk != taslak.sureDk.value ||
            mevcut.saatDk != taslak.saatDk.value ||
            mevcut.hatirlatici != taslak.hatirlatici.value ||
            mevcut.ders != taslak.ders.value;
        if (degisti) {
          guncellenecek.add((
            mevcut,
            GorevlerCompanion(
              tarih: Value(yeniGun),
              ilkTarih: mevcut.tarih == yeniGun
                  ? const Value.absent()
                  : const Value(null),
              baslik: taslak.baslik,
              notMetni: taslak.notMetni,
              sureDk: taslak.sureDk,
              saatDk: taslak.saatDk,
              hatirlatici: taslak.hatirlatici,
              ders: taslak.ders,
              guncellendi: Value(an),
              kirli: const Value(true),
            ),
          ));
        }
      }
    }
    if (yazilacak.isEmpty && silinecek.isEmpty && guncellenecek.isEmpty) {
      return;
    }
    await transaction(() async {
      for (final (s, zaman) in silinecek) {
        await (update(gorevler)..where((t) => t.id.equals(s.id))).write(
          GorevlerCompanion(
            silindi: const Value(true),
            guncellendi: Value(zaman),
            kirli: const Value(true),
          ),
        );
      }
      for (final (m, c) in guncellenecek) {
        await (update(gorevler)..where((t) => t.id.equals(m.id))).write(c);
      }
      for (final y in yazilacak) {
        await into(gorevler).insertOnConflictUpdate(y);
      }
    });
  }

  GorevlerCompanion _gorevTaslagi(
    KonuTekrari t,
    List<TekrarAdimi> plan,
    int adim,
    String gun,
    String? ilk,
  ) {
    final is_ = plan[adim].is_;
    return GorevlerCompanion(
      id: Value(tekrarGorevId(t.id, adim)),
      guncellendi: Value(simdi()),
      kirli: const Value(true),
      silindi: const Value(false),
      yapildi: const Value(false),
      baslik: Value(tekrarBasligi(t.konu, adim)),
      ders: Value(t.ders),
      tarih: Value(gun),
      ilkTarih: Value(ilk),
      saatDk: Value(t.saatDk),
      sureDk: Value(t.sureDk),
      hatirlatici: Value(t.hatirlatici && t.saatDk != null),
      hatirlatmaDk: const Value(null),
      alarm: const Value(false),
      notMetni: Value(is_.isEmpty ? null : is_),
      renk: const Value(null),
      tekrar: const Value(null),
      tekrarBitis: const Value(null),
      seriId: const Value(null),
      sablonId: const Value(null),
      etkinlik: const Value(false),
      konuTekrarId: Value(t.id),
      tekrarAdimi: Value(adim),
    );
  }
}
