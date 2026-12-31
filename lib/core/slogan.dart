import 'package:material_ui/material_ui.dart';

import 'renkler.dart';

/// Uygulamanın sloganı. Tek yerde durur; her ekran buradan alır.
const sloganUst = 'Yorulmak serbest, durmak yasak.';
const sloganAlt = 'Gayemiz Kızılelma!';

/// İki satırlık slogan: ilki sakin gri, ikincisi kalın ve "Kızılelma!" kızıl.
class Slogan extends StatelessWidget {
  const Slogan({super.key, this.kucuk = false});

  /// Odak ekranı için biraz küçük yazı.
  final bool kucuk;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final koyu = Theme.of(context).brightness == Brightness.dark;
    // Açık zeminde koyu kızıl (okunurluk için 4.5:1 kontrast), koyu zeminde parlak kızıl.
    final kizil = koyu ? Renkler.kizil : Renkler.kizilKoyu;
    final ust = (kucuk ? t.bodyMedium : t.bodyLarge)?.copyWith(
      color: cs.onSurfaceVariant,
      fontWeight: FontWeight.w500,
    );
    final alt = (kucuk ? t.titleMedium : t.titleLarge)?.copyWith(
      fontWeight: FontWeight.w700,
      color: cs.onSurface,
    );
    return Semantics(
      label: '$sloganUst $sloganAlt',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(sloganUst, style: ust, textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Gayemiz '),
                TextSpan(
                  text: 'Kızılelma!',
                  style: TextStyle(color: kizil),
                ),
              ],
            ),
            style: alt,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
