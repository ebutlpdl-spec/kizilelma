import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ortam.dart';
import '../../servisler/web_push.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../takvim/gorev_bildirimleri.dart';
import '../ortak/bilesenler.dart';

/// Web sürümünde (iPhone ana ekran uygulaması) uygulama kapalıyken de bildirim.
/// Android uygulamasında gerekmez: bildirimler telefonun kendisinde zamanlanır.
/// Kutu sadece web sürümünde, hesap varken görünür.
class PushKarti extends ConsumerStatefulWidget {
  const PushKarti({super.key});

  @override
  ConsumerState<PushKarti> createState() => _PushKartiState();
}

class _PushKartiState extends ConsumerState<PushKarti> {
  PushDurumu? _durum;
  bool _bekliyor = false;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    final d = await pushDurumu();
    if (mounted) setState(() => _durum = d);
  }

  Future<void> _ac() async {
    final depo = ref.read(uzakDepoProvider);
    if (depo == null) return;
    // İzin ilk iş istenir (iPhone sadece dokunuşun hemen ardından sorar).
    if (!await pushIzinIste()) {
      await _yukle();
      if (mounted) {
        bilgiVer(
          context,
          'Bildirim izni verilmedi. iPhone: Ayarlar > Bildirimler > Kızılelma\'dan açabilirsin.',
        );
      }
      return;
    }
    setState(() => _bekliyor = true);
    try {
      // Sunucu hazırlığı: zamanlayıcı ve anahtar (ilk açan kişide bir kez olur).
      await depo.pushHazirla(Ortam.supabaseUrl, Ortam.supabaseAnonKey);
      final anahtar = await depo.pushGenelAnahtar();
      if (anahtar == null) {
        if (mounted) {
          bilgiVer(
            context,
            'Sunucuda bildirim fonksiyonu yok. Bildirim kurulum rehberindeki 2. adım yapılınca açılır.',
          );
        }
        return;
      }
      final ab = await pushAboneOl(anahtar);
      if (ab == null) {
        await _yukle();
        if (mounted) {
          bilgiVer(
            context,
            'Bildirim izni verilmedi. iPhone: Ayarlar > Bildirimler > Kızılelma\'dan açabilirsin.',
          );
        }
        return;
      }
      await depo.pushKaydet(ab.endpoint, ab.p256dh, ab.auth);
      final db = ref.read(veritabaniProvider);
      await db.ayarBayrak(AyarAnahtari.pushAcik, true);
      // Zaten kurulu hatırlatıcılar sunucuya da yazılsın.
      await db.bildirimleriYenile(ref.read(bugunProvider));
      await _yukle();
      if (mounted) {
        bilgiVer(
          context,
          'Bildirimler açıldı. Uygulama kapalıyken de odak bitişi ve görev hatırlatıcıları gelir.',
        );
      }
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  Future<void> _kapat() async {
    final depo = ref.read(uzakDepoProvider);
    setState(() => _bekliyor = true);
    try {
      final adres = await pushVazgec();
      if (adres != null && depo != null) {
        try {
          await depo.pushBirak(adres);
        } catch (_) {}
      }
      await ref
          .read(veritabaniProvider)
          .ayarBayrak(AyarAnahtari.pushAcik, false);
      await _yukle();
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || !Ortam.hesapBagli || ref.watch(uzakDepoProvider) == null) {
      return const SizedBox.shrink();
    }
    final d = _durum;
    if (d == null || d == PushDurumu.desteklenmiyor) {
      return const SizedBox.shrink();
    }
    final acik = d == PushDurumu.acik;
    final String alt = switch (d) {
      PushDurumu.anaEkranaEkle => 'iPhone\'da bildirim için Safari\'de Paylaş > "Ana Ekrana Ekle" ile ekleyip uygulamayı oradan aç.',
      PushDurumu.izinVerilmedi => 'İzin reddedilmiş. iPhone: Ayarlar > Bildirimler > Kızılelma\'dan aç, sonra buraya dön.',
      PushDurumu.acik => 'Açık. Uygulama kapalıyken de odak bitişi ve görev hatırlatıcıları gelir.',
      _ =>
        'Uygulama kapalıyken de odak bitişi ve görev hatırlatıcıları gelsin.',
    };
    final ekle = d == PushDurumu.anaEkranaEkle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Baslik('Bildirimler'),
        Kutu(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: SwitchListTile(
            secondary: const Icon(Symbols.notifications_active),
            title: const Text('Kapalıyken de bildirim al'),
            subtitle: Text(alt),
            value: acik,
            onChanged: (_bekliyor || ekle || d == PushDurumu.izinVerilmedi)
                ? null
                : (v) => v ? _ac() : _kapat(),
          ),
        ),
      ],
    );
  }
}
