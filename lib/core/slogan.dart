import 'package:material_ui/material_ui.dart';

import 'renkler.dart';

/// Uygulamanın sloganı. Tek yerde durur; her ekran buradan alır.
const sloganUst = 'Yorulmak serbest, durmak yasak.';
const sloganAlt = 'Gayemiz Kızılelma!';

/// İki satırlık slogan: ilki sakin gri, ikincisi kalın ve "Kızılelma!" kızıl.
class Slogan extends StatelessWidget {
  const Slogan({super.key, this.kucuk = false, this.ortala = true});

  /// Ana sayfa şeridi ve odak ekranı için biraz küçük yazı.
  final bool kucuk;
  final bool ortala;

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
        crossAxisAlignment: ortala
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            sloganUst,
            style: ust,
            textAlign: ortala ? TextAlign.center : TextAlign.start,
          ),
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
            textAlign: ortala ? TextAlign.center : TextAlign.start,
          ),
        ],
      ),
    );
  }
}

/// Ana sayfadaki ince slogan şeridi: beyaz kart, sol kenarı kızıl çizgi.
class SloganSeridi extends StatelessWidget {
  const SloganSeridi({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: Renkler.kizil),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Slogan(kucuk: true, ortala: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
