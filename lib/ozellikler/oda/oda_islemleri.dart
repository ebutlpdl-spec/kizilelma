import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../veri/hesap.dart';

/// Üyesi olunan oda.
class Oda {
  const Oda({
    required this.id,
    required this.ad,
    required this.kod,
    required this.uyeSayisi,
  });
  final String id;
  final String ad;
  final String kod;
  final int uyeSayisi;

  factory Oda.json(Map<String, dynamic> j) => Oda(
    id: j['id'] as String,
    ad: j['ad'] as String,
    kod: j['davet_kodu'] as String,
    uyeSayisi: (j['uye_sayisi'] as num?)?.toInt() ?? 1,
  );
}

/// Oda tablosundaki bir satır. Sadece sunucunun oda_tablosu() fonksiyonunun
/// döndürdükleri var: soru sayısı, doğru/yanlış, not, uyku saati YOK.
class OdaUyesi {
  const OdaUyesi({
    required this.id,
    required this.ad,
    this.ben = false,
    this.bugunDk = 0,
    this.haftaDk = 0,
    this.calismaSerisi = 0,
    this.uykuSerisi = 0,
    this.hedefeUlasti = false,
    this.calisiyorDers,
    this.calisiyorDk,
    this.ortakSeansId,
    this.cikisSayisi,
    this.sonDenemeNet,
  });
  final String id;
  final String ad;
  final bool ben;
  final int bugunDk;
  final int haftaDk;
  final int calismaSerisi;
  final int uykuSerisi;
  final bool hedefeUlasti;

  /// null: çalışmıyor ya da kişi gizledi. "-": ders seçmeden çalışıyor.
  final String? calisiyorDers;
  final int? calisiyorDk;
  final String? ortakSeansId;

  /// null: kişi gizledi.
  final int? cikisSayisi;

  /// null: kişi açmadı ya da deneme yok.
  final double? sonDenemeNet;

  bool get calisiyor => calisiyorDers != null;

  factory OdaUyesi.json(Map<String, dynamic> j) => OdaUyesi(
    id: j['user_id'] as String,
    ad: j['ad'] as String? ?? 'Öğrenci',
    ben: j['ben'] as bool? ?? false,
    bugunDk: (j['bugun_dk'] as num?)?.toInt() ?? 0,
    haftaDk: (j['hafta_dk'] as num?)?.toInt() ?? 0,
    calismaSerisi: (j['calisma_serisi'] as num?)?.toInt() ?? 0,
    uykuSerisi: (j['uyku_serisi'] as num?)?.toInt() ?? 0,
    hedefeUlasti: j['hedefe_ulasti'] as bool? ?? false,
    calisiyorDers: j['calisiyor_ders'] as String?,
    calisiyorDk: (j['calisiyor_dk'] as num?)?.toInt(),
    ortakSeansId: j['ortak_seans_id'] as String?,
    cikisSayisi: (j['cikis_sayisi'] as num?)?.toInt(),
    sonDenemeNet: (j['son_deneme_net'] as num?)?.toDouble(),
  );
}

/// Odada başlatılmış birlikte seans.
class OrtakSeans {
  const OrtakSeans({
    required this.id,
    required this.odaId,
    required this.baslatan,
    required this.baslatanAd,
    this.ders,
    required this.sureDk,
    required this.baslangic,
    required this.bitis,
  });
  final String id;
  final String odaId;
  final String baslatan;
  final String baslatanAd;
  final String? ders;
  final int sureDk;
  final DateTime baslangic;
  final DateTime bitis;

  /// Bitişe kalan tam dakika (en az 0).
  int kalanDk(DateTime simdi) {
    final sn = bitis.difference(simdi).inSeconds;
    return sn <= 0 ? 0 : (sn / 60).ceil();
  }

  bool suren(DateTime simdi) => bitis.isAfter(simdi);

  factory OrtakSeans.json(Map<String, dynamic> j) => OrtakSeans(
    id: j['id'] as String,
    odaId: j['oda_id'] as String,
    baslatan: j['baslatan'] as String,
    baslatanAd: j['baslatan_ad'] as String? ?? 'Öğrenci',
    ders: j['ders'] as String?,
    sureDk: (j['sure_dk'] as num).toInt(),
    baslangic: DateTime.parse(j['baslangic'] as String),
    bitis: DateTime.parse(j['bitis'] as String),
  );
}

/// Sıralama: haftalık çalışma süresi, eşitse bugünkü süre, sonra ad.
/// (Sunucu da aynı sırayla döndürür; burada yeniden sıralanır ki
/// tutarlı olsun.)
List<OdaUyesi> siralaUyeler(List<OdaUyesi> l) => [...l]
  ..sort((a, b) {
    final h = b.haftaDk.compareTo(a.haftaDk);
    if (h != 0) return h;
    final g = b.bugunDk.compareTo(a.bugunDk);
    if (g != 0) return g;
    return a.ad.toLowerCase().compareTo(b.ad.toLowerCase());
  });

/// Sıra numaraları: eşit süreli kişiler aynı sırayı alır (1, 2, 2, 4).
List<int> siraNumaralari(List<OdaUyesi> sirali) {
  final l = <int>[];
  for (var i = 0; i < sirali.length; i++) {
    if (i > 0 && sirali[i].haftaDk == sirali[i - 1].haftaDk) {
      l.add(l[i - 1]);
    } else {
      l.add(i + 1);
    }
  }
  return l;
}

/// "Kimya çalışıyor · 38 dk" ya da ders yoksa "Çalışıyor · 38 dk".
String calisiyorMetni(String ders, int? dk) {
  final bas = ders == '-' || ders.trim().isEmpty
      ? 'Çalışıyor'
      : '$ders çalışıyor';
  return dk == null ? bas : '$bas · $dk dk';
}

/// Davet kodunu düzeltir: boşlukları atar, büyük harfe çevirir.
/// Türkçe klavyede "i" yazılırsa "I" olur (kodda İ yok).
String kodDuzelt(String s) => s
    .replaceAll(RegExp(r'\s'), '')
    .replaceAll('ı', 'I')
    .replaceAll('i', 'I')
    .replaceAll('İ', 'I')
    .toUpperCase();

bool kodGecerli(String s) => RegExp(r'^[A-Z0-9]{6}$').hasMatch(s);

/// Oda işlemleri için sunucu katmanı (testte sahtesi kullanılır).
abstract class OdaDeposu {
  String get kullaniciId;
  Future<List<Oda>> odalarim();
  Future<Oda> kur(String ad);
  Future<String> katil(String kod);
  Future<void> ayril(String odaId);
  Future<List<OdaUyesi>> tablo(String odaId);
  Future<List<OrtakSeans>> ortakSeanslar(String odaId);
  Future<String> ortakSeansBaslat(String odaId, int sureDk, String? ders);

  /// Odadaki birlikte seans değişikliklerini dinler (Realtime).
  /// Dönen fonksiyon dinlemeyi kapatır.
  void Function() dinle(String odaId, void Function() degisti);
}

class SupabaseOdaDeposu implements OdaDeposu {
  SupabaseOdaDeposu(this._c, this.kullaniciId);
  final SupabaseClient _c;
  @override
  final String kullaniciId;

  List<Map<String, dynamic>> _liste(Object? r) => [
    for (final x in (r as List? ?? const []))
      Map<String, dynamic>.from(x as Map),
  ];

  @override
  Future<List<Oda>> odalarim() async =>
      _liste(await _c.rpc<dynamic>('odalarim')).map(Oda.json).toList();

  @override
  Future<Oda> kur(String ad) async {
    final l = _liste(await _c.rpc<dynamic>('oda_kur', params: {'p_ad': ad}));
    return Oda.json({...l.single, 'uye_sayisi': 1});
  }

  @override
  Future<String> katil(String kod) async =>
      await _c.rpc<dynamic>('odaya_katil', params: {'p_kod': kod}) as String;

  @override
  Future<void> ayril(String odaId) =>
      _c.rpc<dynamic>('odadan_ayril', params: {'p_oda': odaId});

  @override
  Future<List<OdaUyesi>> tablo(String odaId) async =>
      _liste(await _c.rpc<dynamic>('oda_tablosu', params: {'p_oda': odaId}))
          .map(OdaUyesi.json)
          .toList();

  @override
  Future<List<OrtakSeans>> ortakSeanslar(String odaId) async {
    final r = await _c
        .from('ortak_seanslar')
        .select()
        .eq('oda_id', odaId)
        .gt('bitis', DateTime.now().toUtc().toIso8601String())
        .order('baslangic');
    return r.map(OrtakSeans.json).toList();
  }

  @override
  Future<String> ortakSeansBaslat(
    String odaId,
    int sureDk,
    String? ders,
  ) async => await _c.rpc<dynamic>(
    'ortak_seans_baslat',
    params: {'p_oda': odaId, 'p_sure_dk': sureDk, 'p_ders': ders},
  ) as String;

  @override
  void Function() dinle(String odaId, void Function() degisti) {
    final kanal = _c
        .channel('oda-$odaId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'ortak_seanslar',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'oda_id',
            value: odaId,
          ),
          callback: (_) => degisti(),
        )
        .subscribe();
    return () => _c.removeChannel(kanal);
  }
}

/// Giriş yapılmışsa oda katmanı; değilse null.
final odaDeposuProvider = Provider<OdaDeposu?>((ref) {
  final s = ref.watch(oturumProvider).value;
  if (s == null || !supabaseHazir) return null;
  return SupabaseOdaDeposu(Supabase.instance.client, s.user.id);
});

/// Üyesi olunan odalar.
final odalarimProvider = FutureProvider.autoDispose<List<Oda>>((ref) async {
  final d = ref.watch(odaDeposuProvider);
  if (d == null) return const [];
  return d.odalarim();
});

/// Bir odanın tablosu (sıralı).
final odaTablosuProvider = FutureProvider.autoDispose
    .family<List<OdaUyesi>, String>((ref, odaId) async {
      final d = ref.watch(odaDeposuProvider);
      if (d == null) return const [];
      return siralaUyeler(await d.tablo(odaId));
    });

/// Odada süren birlikte seanslar.
final ortakSeanslarProvider = FutureProvider.autoDispose
    .family<List<OrtakSeans>, String>((ref, odaId) async {
      final d = ref.watch(odaDeposuProvider);
      if (d == null) return const [];
      return d.ortakSeanslar(odaId);
    });
