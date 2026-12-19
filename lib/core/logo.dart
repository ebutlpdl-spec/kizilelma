import 'package:material_ui/material_ui.dart';

import 'renkler.dart';

/// Kızılelma logosu (optik form): 4x4 cevap baloncuğu, dolu kızıl baloncuklar
/// soldan sağa basamak gibi yükselir. Vektör olarak çizilir, her boyutta net.
class KizilelmaLogo extends StatelessWidget {
  const KizilelmaLogo({super.key, this.boyut = 96, this.kutulu = false});
  final double boyut;

  /// Beyaz yuvarlatılmış kare içinde mi?
  final bool kutulu;

  @override
  Widget build(BuildContext context) {
    final cizim = CustomPaint(
      size: Size.square(boyut),
      painter: _LogoBoyaci(
        bosRenk: Theme.of(context).brightness == Brightness.dark && !kutulu
            ? const Color(0xFF4A5068)
            : Renkler.gri,
        olcek: kutulu ? 1.0 : 1.12,
      ),
    );
    return Semantics(
      label: 'Kızılelma logosu',
      image: true,
      child: kutulu
          ? Container(
              width: boyut,
              height: boyut,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(boyut * 0.22),
                border: Border.all(color: Renkler.kenarlik),
              ),
              child: cizim,
            )
          : cizim,
    );
  }
}

class _LogoBoyaci extends CustomPainter {
  _LogoBoyaci({required this.bosRenk, required this.olcek});
  final Color bosRenk;
  final double olcek;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 512;
    const xs = [148.0, 220.0, 292.0, 364.0];
    const ys = [364.0, 292.0, 220.0, 148.0];
    final dolu = Paint()..isAntiAlias = true;
    final bos = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10 * k * olcek
      ..color = bosRenk;
    for (var i = 0; i < 4; i++) {
      for (var j = 0; j < 4; j++) {
        final m = Offset(
          (256 + (xs[i] - 256) * olcek) * k,
          (256 + (ys[j] - 256) * olcek) * k,
        );
        if (j <= i) {
          dolu.color = (i == 3 && j == 3) ? Renkler.kizilKoyu : Renkler.kizil;
          canvas.drawCircle(m, 29 * k * olcek, dolu);
        } else {
          canvas.drawCircle(m, 24 * k * olcek, bos);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_LogoBoyaci eski) => eski.bosRenk != bosRenk;
}

/// Logo + "Kızılelma" + slogan (açılış ve giriş ekranları).
class LogoBasligi extends StatelessWidget {
  const LogoBasligi({super.key, this.boyut = 104});
  final double boyut;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KizilelmaLogo(boyut: boyut),
        const SizedBox(height: 14),
        Text('Kızılelma', style: t.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'Her gün biraz daha ileri',
          style: t.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
