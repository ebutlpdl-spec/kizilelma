import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/tema.dart';

/// Alt menü: Ana sayfa, Takvim, ortada büyük "+" (Soru kaydı), Defterler, Oda.
class AnaKabuk extends StatelessWidget {
  const AnaKabuk({super.key, required this.kabuk});
  final StatefulNavigationShell kabuk;

  @override
  Widget build(BuildContext context) {
    final r = context.renk;
    Widget sekme(int i, IconData ikon, String ad) {
      final secili = kabuk.currentIndex == i;
      final renk = secili ? r.secondary : r.onSurfaceVariant;
      return Expanded(
        child: Semantics(
          selected: secili,
          button: true,
          label: ad,
          child: InkResponse(
            onTap: () =>
                kabuk.goBranch(i, initialLocation: i == kabuk.currentIndex),
            child: SizedBox(
              height: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ikon, color: renk, fill: secili ? 1 : 0, size: 24),
                  const SizedBox(height: 4),
                  ExcludeSemantics(
                    child: Text(
                      ad,
                      style: context.yazi.labelSmall?.copyWith(
                        color: secili ? r.onSurface : r.onSurfaceVariant,
                        fontWeight: secili ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: kabuk,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: r.surface,
          border: Border(top: BorderSide(color: r.outline)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                sekme(0, Symbols.home, 'Ana sayfa'),
                sekme(1, Symbols.calendar_month, 'Takvim'),
                Expanded(
                  child: Center(
                    child: Tooltip(
                      message: 'Soru kaydı',
                      child: Material(
                        color: r.secondary,
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => context.push('/soru'),
                          child: const SizedBox.square(
                            dimension: 56,
                            child: Icon(
                              Symbols.add,
                              color: Colors.white,
                              size: 30,
                              weight: 600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                sekme(2, Symbols.menu_book, 'Defterler'),
                sekme(3, Symbols.groups, 'Oda'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
