import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import 'gorev_islemleri.dart';
import 'takvim_modeli.dart';

/// Takvim panosu: "Kopyala" ile alınan görev ve en son yapıştırılan kopya.
class PanoDurumu {
  const PanoDurumu(this.gorev, {this.sonId, this.sonMetin});
  final Gorev gorev;

  /// En son yapıştırılan kopyanın kimliği ("Geri al" için).
  final String? sonId;
  final String? sonMetin;
}

/// Kopyalanan görev. Pano doluyken boş bir saate (ay görünümünde bir güne)
/// dokunmak görevi oraya yapıştırır; "Bitti" ile pano boşalır.
class Pano extends Notifier<PanoDurumu?> {
  @override
  PanoDurumu? build() => null;

  void kopyala(Gorev g) => state = PanoDurumu(g);
  void bosalt() => state = null;

  /// Görevin bir kopyasını [gun]e yapıştırır. [saatDk] verilmezse
  /// görevin kendi saati kullanılır; tüm gün görev tüm gün kalır.
  Future<void> yapistir({required String gun, int? saatDk}) async {
    final p = state;
    if (p == null) return;
    HapticFeedback.lightImpact();
    final db = ref.read(veritabaniProvider);
    final id = await db.gorevYapistir(p.gorev, gun: gun, saatDk: saatDk);
    final yeni = await (db.select(
      db.gorevler,
    )..where((t) => t.id.equals(id))).getSingle();
    state = PanoDurumu(
      p.gorev,
      sonId: id,
      sonMetin: [
        tarihYaz(gun, gunAdi: true, yil: false),
        if (yeni.saatDk != null) saatAraligi(yeni.saatDk!, yeni.sureDk),
      ].join(' · '),
    );
  }

  /// En son yapıştırılan kopyayı siler.
  Future<void> geriAl() async {
    final p = state;
    if (p?.sonId == null) return;
    final db = ref.read(veritabaniProvider);
    final g = await (db.select(
      db.gorevler,
    )..where((t) => t.id.equals(p!.sonId!))).getSingleOrNull();
    if (g != null) await db.gorevSil(g);
    state = PanoDurumu(p!.gorev);
  }
}

final panoProvider = NotifierProvider<Pano, PanoDurumu?>(Pano.new);

extension GorevYapistir on Veritabani {
  /// Görevin bağımsız bir kopyasını oluşturur (tekrarı ve tamamlanma
  /// durumu kopyalanmaz). Yeni görevin kimliğini döndürür.
  Future<String> gorevYapistir(
    Gorev k, {
    required String gun,
    int? saatDk,
  }) async {
    final id = yeniId();
    int? bas;
    if (k.saatDk != null) {
      // Bitiş gece yarısını geçerse görev ertesi güne taşar.
      bas = (saatDk ?? k.saatDk!).clamp(0, 1440 - 15);
    }
    await gorevKaydet(
      GorevlerCompanion.insert(
        id: id,
        guncellendi: simdi(),
        baslik: k.baslik,
        tarih: gun,
        ders: Value(k.ders),
        saatDk: Value(bas),
        sureDk: Value(k.sureDk),
        hatirlatici: Value(k.hatirlatici),
        hatirlatmaDk: Value(k.hatirlatmaDk),
        alarm: Value(k.alarm),
        renk: Value(k.renk),
        notMetni: Value(k.notMetni),
        etkinlik: Value(k.etkinlik),
      ),
    );
    return id;
  }
}

/// Pano doluyken takvimin altında duran çubuk.
class PanoCubugu extends ConsumerWidget {
  const PanoCubugu({super.key, required this.ipucu});

  /// Görünüme göre "bir saate dokun" / "bir güne dokun".
  final String ipucu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(panoProvider);
    if (p == null) return const SizedBox.shrink();
    final renk = gorevRengi(renk: p.gorev.renk, ders: p.gorev.ders);
    final ikincil = context.yazi.bodySmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Material(
      elevation: 8,
      color: context.renk.surfaceContainerHigh,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Icon(Symbols.content_paste, color: renk),
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.sonMetin == null
                            ? '"${p.gorev.baslik}" kopyalandı'
                            : 'Yapıştırıldı',
                        style: context.yazi.bodyLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(p.sonMetin ?? ipucu, style: ikincil),
                    ],
                  ),
                ),
              ),
              if (p.sonId != null)
                TextButton(
                  onPressed: () => ref.read(panoProvider.notifier).geriAl(),
                  child: const Text('Geri al'),
                ),
              FilledButton.tonal(
                onPressed: () => ref.read(panoProvider.notifier).bosalt(),
                child: const Text('Bitti'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
