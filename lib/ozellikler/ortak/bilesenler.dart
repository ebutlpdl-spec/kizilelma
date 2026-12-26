import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/tema.dart';

/// Beyaz kart (1 px kenarlık, 16 köşe).
class Kutu extends StatelessWidget {
  const Kutu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.renk,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? renk;

  @override
  Widget build(BuildContext context) {
    final icerik = Padding(padding: padding, child: child);
    return Card(
      color: renk,
      clipBehavior: Clip.antiAlias,
      child: onTap == null && onLongPress == null
          ? icerik
          : InkWell(onTap: onTap, onLongPress: onLongPress, child: icerik),
    );
  }
}

/// Bölüm başlığı.
class Baslik extends StatelessWidget {
  const Baslik(this.metin, {super.key, this.sag});
  final String metin;
  final Widget? sag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Row(
      children: [
        Expanded(child: Text(metin, style: context.yazi.titleMedium)),
        ?sag,
      ],
    ),
  );
}

/// Boş ekran: "Henüz kayıt yok" ve ne yapılacağı.
class BosDurum extends StatelessWidget {
  const BosDurum({
    super.key,
    required this.ikon,
    this.baslik = 'Henüz kayıt yok',
    required this.aciklama,
    this.buton,
  });
  final IconData ikon;
  final String baslik;
  final String aciklama;
  final Widget? buton;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 40, color: context.renk.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(
          baslik,
          style: context.yazi.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          aciklama,
          textAlign: TextAlign.center,
          style: context.yazi.bodyMedium?.copyWith(
            color: context.renk.onSurfaceVariant,
          ),
        ),
        if (buton != null) ...[const SizedBox(height: 16), buton!],
      ],
    ),
  );
}

/// Eksi / artı ile sayı girme.
class SayiGirici extends StatelessWidget {
  const SayiGirici({
    super.key,
    required this.etiket,
    required this.deger,
    required this.degisti,
    this.adim = 1,
    this.enAz = 0,
    this.enCok = 999,
    this.renk,
    this.birim,
    this.buyuk = false,
  });
  final String etiket;
  final int deger;
  final ValueChanged<int> degisti;
  final int adim;
  final int enAz;
  final int enCok;
  final Color? renk;
  final String? birim;
  final bool buyuk;

  @override
  Widget build(BuildContext context) {
    final r = renk ?? context.renk.onSurface;
    return Row(
      children: [
        Expanded(
          child: Text(
            etiket,
            style: (buyuk ? context.yazi.titleMedium : context.yazi.bodyLarge)
                ?.copyWith(color: renk != null ? r : null),
          ),
        ),
        IconButton.outlined(
          tooltip: '$etiket azalt',
          onPressed: deger - adim >= enAz ? () => degisti(deger - adim) : null,
          icon: const Icon(Symbols.remove),
        ),
        SizedBox(
          width: birim == null ? (buyuk ? 64 : 56) : 76,
          child: Text(
            birim == null ? '$deger' : '$deger $birim',
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            style:
                (buyuk ? context.yazi.headlineMedium : context.yazi.titleMedium)
                    ?.copyWith(fontFamily: 'SpaceGrotesk'),
          ),
        ),
        IconButton.outlined(
          tooltip: '$etiket artır',
          onPressed: deger + adim <= enCok ? () => degisti(deger + adim) : null,
          icon: const Icon(Symbols.add),
        ),
      ],
    );
  }
}

/// Yuvarlak ilerleme halkası.
class Halka extends StatelessWidget {
  const Halka({
    super.key,
    required this.oran,
    required this.boyut,
    this.kalinlik = 10,
    this.renk,
    this.child,
  });
  final double oran;
  final double boyut;
  final double kalinlik;
  final Color? renk;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: boyut,
    child: CustomPaint(
      painter: _HalkaBoyaci(
        oran: oran.clamp(0, 1).toDouble(),
        kalinlik: kalinlik,
        renk: renk ?? context.renk.secondary,
        iz: context.renk.outline,
      ),
      child: Center(child: child),
    ),
  );
}

class _HalkaBoyaci extends CustomPainter {
  _HalkaBoyaci({
    required this.oran,
    required this.kalinlik,
    required this.renk,
    required this.iz,
  });
  final double oran;
  final double kalinlik;
  final Color renk;
  final Color iz;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(
      kalinlik / 2,
      kalinlik / 2,
      size.width - kalinlik,
      size.height - kalinlik,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = kalinlik
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = iz);
    if (oran > 0) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        math.pi * 2 * oran,
        false,
        p..color = renk,
      );
    }
  }

  @override
  bool shouldRepaint(_HalkaBoyaci e) =>
      e.oran != oran || e.renk != renk || e.iz != iz || e.kalinlik != kalinlik;
}

/// Küçük renkli etiket.
class Etiket extends StatelessWidget {
  const Etiket(this.metin, {super.key, required this.renk});
  final String metin;
  final Color renk;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: renk.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      metin,
      style: context.yazi.labelSmall?.copyWith(
        color: context.koyuMu
            ? Color.lerp(renk, Colors.white, 0.35)
            // Açık zeminde 4.5:1 kontrast için koyulaştır.
            : Color.lerp(renk, Colors.black, 0.3),
      ),
    ),
  );
}

/// Yatay kaydırılan seçim çipleri.
class SecimCipleri<T> extends StatelessWidget {
  const SecimCipleri({
    super.key,
    required this.secenekler,
    required this.secili,
    required this.secildi,
    required this.yazi,
  });
  final List<T> secenekler;
  final T? secili;
  final ValueChanged<T> secildi;
  final String Function(T) yazi;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: secenekler.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final s = secenekler[i];
        return ChoiceChip(
          label: Text(yazi(s)),
          selected: s == secili,
          onSelected: (_) => secildi(s),
        );
      },
    ),
  );
}

/// Kısa bilgi mesajı.
void bilgiVer(BuildContext context, String mesaj) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mesaj)));
}

/// Pencereyi ya da sayfayı kapatır; sadece hâlâ en üstteyse. Kaydetme sürerken
/// kullanıcı pencereyi kendisi kapattıysa düz `Navigator.pop` arkadaki sayfayı
/// da kapatır ve ekran bomboş (beyaz) kalır.
bool kapat(BuildContext context) {
  if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
    return false;
  }
  if (Navigator.canPop(context)) {
    Navigator.pop(context);
  } else {
    // Sayfa doğrudan adresle açılmış, altında başka sayfa yok.
    GoRouter.maybeOf(context)?.go('/ana');
  }
  return true;
}

/// Kaydetme sürerken düğmeye yeniden dokunulursa ikinci kez kaydetmez.
mixin TekSefer<T extends StatefulWidget> on State<T> {
  bool _suruyor = false;

  Future<void> tekSefer(Future<void> Function() islem) async {
    if (_suruyor || ModalRoute.of(context)?.isCurrent == false) return;
    _suruyor = true;
    try {
      await islem();
    } finally {
      _suruyor = false;
    }
  }
}

/// Onay penceresi.
Future<bool> onayIste(
  BuildContext context,
  String baslik,
  String metin, {
  String evet = 'Sil',
}) async {
  final s = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(baslik),
      content: Text(metin),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(evet),
        ),
      ],
    ),
  );
  return s ?? false;
}

/// Yeşil "MAARİF" işareti: Maarif müfredatı seçiliyken ekran başlıklarında
/// ve Maarif'e göre kaydedilen kayıtlarda görünür.
class MaarifRozeti extends StatelessWidget {
  const MaarifRozeti({super.key, this.kucuk = false});
  final bool kucuk;

  @override
  Widget build(BuildContext context) {
    final koyu = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Maarif müfredatı',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: kucuk ? 6 : 9,
          vertical: kucuk ? 1 : 3,
        ),
        decoration: BoxDecoration(
          color: koyu ? const Color(0xFF173524) : const Color(0xFFE7F5EC),
          border: Border.all(
            color: koyu ? const Color(0xFF2B5A3B) : const Color(0xFFB7E0C3),
          ),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          'MAARİF',
          style: TextStyle(
            fontSize: kucuk ? 10 : 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            color: koyu ? const Color(0xFF8CD9A3) : const Color(0xFF1F6E33),
          ),
        ),
      ),
    );
  }
}
