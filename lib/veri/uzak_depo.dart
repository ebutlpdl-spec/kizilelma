import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Aynı hesabın açık cihazları arasındaki canlı bağlantı. Sadece "değişiklik
/// var" haberi gider; kayıtların kendisi her zamanki senkronla alınır.
abstract class CanliBaglanti {
  /// Diğer cihazlara haber verir.
  void haberVer();
  void kapat();
}

/// Sunucu (Supabase) ile konuşan katman. Senkronizasyon bu arayüzü kullanır;
/// testlerde bellekte çalışan sahte bir sürümü kullanılır.
abstract class UzakDepo {
  String get kullaniciId;

  /// public.kayitlar: {tablo, id, veri, silindi, guncellendi}
  Future<void> kayitlariYaz(List<Map<String, dynamic>> satirlar);

  /// [sonra]dan sonra sunucuya yazılmış kayıtlar (sunucu_zamani'na göre, eskiden yeniye).
  Future<List<Map<String, dynamic>>> kayitlariCek(
    DateTime? sonra, {
    int adet = 1000,
  });

  Future<void> seanslariYaz(List<Map<String, dynamic>> satirlar);
  Future<List<Map<String, dynamic>>> seanslariCek(
    DateTime? sonra, {
    int adet = 1000,
  });

  Future<void> ayarlariYaz(Map<String, dynamic> satir);
  Future<Map<String, dynamic>?> ayarlariCek();

  Future<void> durumYaz(Map<String, dynamic> satir);

  /// Diğer cihazlarla canlı bağlantı kurar. [degisti] haber gelince, [bagli]
  /// bağlantı kurulunca (true) ya da kopunca (false) çağrılır.
  CanliBaglanti canliBaglan({
    required void Function() degisti,
    required void Function(bool) bagli,
  });

  /// iPhone widget'ı için yeni kod üretir; eski kod iptal olur.
  Future<String> widgetKoduYenile();

  /// Widget koduyla okumayı kapatır.
  Future<void> widgetKoduIptal();

  /// Web bildirimi: bu cihazın bildirim adresini kaydeder / siler.
  Future<void> pushKaydet(String endpoint, String p256dh, String auth);
  Future<void> pushBirak(String endpoint);

  /// Sunucudaki dakikalık zamanlayıcıyı kurar (adres ve anon anahtar zaten uygulamada).
  Future<bool> pushHazirla(String sunucu, String anon);

  /// Abone olmak için herkese açık anahtar; yoksa gönderici fonksiyonu bir kez
  /// çalıştırıp ürettirir. Fonksiyon kurulu değilse null.
  Future<String?> pushGenelAnahtar();

  /// Web bildirimi: sunucuda zamanlanan bildirim (uygulama kapalıyken gider).
  Future<void> bildirimPlanla(
    String anahtar,
    DateTime zaman,
    String baslik,
    String govde,
  );
  Future<void> bildirimIptal(String anahtar);

  /// Bekleyen görev bildirimlerinin tamamını [liste] ile değiştirir. Sunucunun
  /// şeması eskiyse (fonksiyon yoksa) hiçbir şey yapmaz ve `false` döner.
  Future<bool> bildirimEsitle(List<Map<String, dynamic>> liste);

  Future<void> fotoYukle(String id, Uint8List veri);
  Future<void> fotoSil(String id);
  Future<Uint8List?> fotoIndir(String id);
}

class _SupabaseCanli implements CanliBaglanti {
  _SupabaseCanli(this._c, this._kanal);
  final SupabaseClient _c;
  final RealtimeChannel _kanal;
  bool _bagli = false, _kapali = false;

  @override
  void haberVer() {
    if (!_bagli || _kapali) return;
    _kanal
        .sendBroadcastMessage(event: 'degisti', payload: {})
        .then((_) {}, onError: (_) {});
  }

  @override
  void kapat() {
    _kapali = true;
    _c.removeChannel(_kanal).then((_) {}, onError: (_) {});
  }
}

/// Supabase ile gerçek sunucu.
class SupabaseDepo implements UzakDepo {
  SupabaseDepo(this._c, this.kullaniciId);
  final SupabaseClient _c;
  @override
  final String kullaniciId;

  static const _foto = 'fotograflar';
  String _yol(String id) => '$kullaniciId/$id.jpg';

  @override
  Future<void> kayitlariYaz(List<Map<String, dynamic>> satirlar) async {
    if (satirlar.isEmpty) return;
    await _c.from('kayitlar').upsert([
      for (final s in satirlar) {...s, 'user_id': kullaniciId},
    ], onConflict: 'user_id,tablo,id');
  }

  @override
  Future<List<Map<String, dynamic>>> kayitlariCek(
    DateTime? sonra, {
    int adet = 1000,
  }) async {
    var q = _c
        .from('kayitlar')
        .select('tablo,id,veri,silindi,guncellendi,sunucu_zamani');
    if (sonra != null) {
      q = q.gt('sunucu_zamani', sonra.toUtc().toIso8601String());
    }
    return await q.order('sunucu_zamani').limit(adet);
  }

  @override
  Future<void> seanslariYaz(List<Map<String, dynamic>> satirlar) async {
    if (satirlar.isEmpty) return;
    await _c.from('odak_seanslari').upsert([
      for (final s in satirlar) {...s, 'user_id': kullaniciId},
    ], onConflict: 'id');
  }

  @override
  Future<List<Map<String, dynamic>>> seanslariCek(
    DateTime? sonra, {
    int adet = 1000,
  }) async {
    var q = _c
        .from('odak_seanslari')
        .select(
          'id,baslangic,bitis,olculen_sn,elle,ders,gun,cikis_sayisi,silindi,guncellendi,sunucu_zamani',
        );
    if (sonra != null) {
      q = q.gt('sunucu_zamani', sonra.toUtc().toIso8601String());
    }
    return await q.order('sunucu_zamani').limit(adet);
  }

  @override
  Future<void> ayarlariYaz(Map<String, dynamic> satir) async {
    await _c.from('ayarlar').upsert({
      ...satir,
      'user_id': kullaniciId,
    }, onConflict: 'user_id');
  }

  @override
  Future<Map<String, dynamic>?> ayarlariCek() async => await _c
      .from('ayarlar')
      .select()
      .eq('user_id', kullaniciId)
      .maybeSingle();

  @override
  Future<void> durumYaz(Map<String, dynamic> satir) async {
    await _c.from('durum').upsert({
      ...satir,
      'user_id': kullaniciId,
    }, onConflict: 'user_id');
  }

  @override
  CanliBaglanti canliBaglan({
    required void Function() degisti,
    required void Function(bool) bagli,
  }) {
    final kanal = _c.channel('hesap-$kullaniciId');
    final canli = _SupabaseCanli(_c, kanal);
    kanal
        .onBroadcast(
          event: 'degisti',
          callback: (_) {
            if (!canli._kapali) degisti();
          },
        )
        .subscribe((durum, _) {
          if (canli._kapali) return;
          canli._bagli = durum == RealtimeSubscribeStatus.subscribed;
          bagli(canli._bagli);
        });
    return canli;
  }

  @override
  Future<String> widgetKoduYenile() async {
    final kod = await _c.rpc('widget_kodu_yenile');
    return kod as String;
  }

  @override
  Future<void> widgetKoduIptal() async {
    await _c.rpc('widget_kodu_iptal');
  }

  @override
  Future<void> pushKaydet(String endpoint, String p256dh, String auth) async {
    await _c.rpc(
      'push_kaydet',
      params: {'p_endpoint': endpoint, 'p_p256dh': p256dh, 'p_auth': auth},
    );
  }

  @override
  Future<void> pushBirak(String endpoint) async {
    await _c.rpc('push_birak', params: {'p_endpoint': endpoint});
  }

  @override
  Future<bool> pushHazirla(String sunucu, String anon) async {
    final r = await _c.rpc(
      'push_hazirla',
      params: {'p_sunucu': sunucu, 'p_anon': anon},
    );
    return r == true;
  }

  @override
  Future<String?> pushGenelAnahtar() async {
    var k = await _c.rpc('push_genel_anahtar') as String?;
    if (k != null && k.isNotEmpty) return k;
    // Anahtar henüz yok: gönderici fonksiyon ilk çalışmada üretir.
    try {
      await _c.functions.invoke('push-gonder', body: const {});
    } catch (_) {
      return null; // Fonksiyon Supabase'e eklenmemiş.
    }
    k = await _c.rpc('push_genel_anahtar') as String?;
    return (k != null && k.isNotEmpty) ? k : null;
  }

  @override
  Future<void> bildirimPlanla(
    String anahtar,
    DateTime zaman,
    String baslik,
    String govde,
  ) async {
    await _c.rpc(
      'bildirim_planla',
      params: {
        'p_anahtar': anahtar,
        'p_zaman': zaman.toUtc().toIso8601String(),
        'p_baslik': baslik,
        'p_govde': govde,
      },
    );
  }

  @override
  Future<void> bildirimIptal(String anahtar) async {
    await _c.rpc('bildirim_iptal', params: {'p_anahtar': anahtar});
  }

  @override
  Future<bool> bildirimEsitle(List<Map<String, dynamic>> liste) async {
    try {
      await _c.rpc('bildirim_esitle', params: {'p_liste': liste});
      return true;
    } on PostgrestException catch (e) {
      // PGRST202: fonksiyon bulunamadı.
      if (e.code == 'PGRST202') return false;
      rethrow;
    }
  }

  @override
  Future<void> fotoYukle(String id, Uint8List veri) async {
    await _c.storage
        .from(_foto)
        .uploadBinary(
          _yol(id),
          veri,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        );
  }

  @override
  Future<void> fotoSil(String id) async {
    await _c.storage.from(_foto).remove([_yol(id)]);
  }

  @override
  Future<Uint8List?> fotoIndir(String id) async {
    try {
      return await _c.storage.from(_foto).download(_yol(id));
    } on StorageException {
      return null;
    }
  }
}
