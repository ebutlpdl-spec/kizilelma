import 'package:material_ui/material_ui.dart';

/// Alt menüdeki sekmeleri tutan kap. Sekme değişince eski sayfa hızla solar,
/// yeni sayfa hafifçe aşağıdan kayarak belirir ("fade through").
///
/// Her sekmenin ağaçtaki yeri hiç değişmez; bu yüzden sekmeler arası geçişte
/// sayfalar baştan kurulmaz, kaydırma konumları ve girilen bilgiler korunur.
/// Görünmeyen sekmelerde TickerMode kapalıdır: animasyonlar ve oda ekranının
/// canlı dinlemesi durur.
class SekmeKabi extends StatefulWidget {
  const SekmeKabi({
    super.key,
    required this.seciliIndex,
    required this.sekmeler,
  });

  final int seciliIndex;
  final List<Widget> sekmeler;

  static const sure = Duration(milliseconds: 240);

  @override
  State<SekmeKabi> createState() => _SekmeKabiState();
}

class _SekmeKabiState extends State<SekmeKabi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _k = AnimationController(
    vsync: this,
    duration: SekmeKabi.sure,
    value: 1,
  );
  int? _onceki;

  // Yeni sekme: gecikmesiz başlar, yumuşak yavaşlayarak oturur.
  late final Animation<double> _girisOpak = CurvedAnimation(
    parent: _k,
    curve: const Interval(0.15, 1, curve: Curves.easeOutCubic),
  );
  late final Animation<Offset> _girisKayma = Tween(
    begin: const Offset(0, 0.018),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _k, curve: Curves.easeOutCubic));

  // Eski sekme: sürenin ilk yarısında solup kaybolur.
  late final Animation<double> _cikisOpak = Tween<double>(begin: 1, end: 0)
      .animate(
        CurvedAnimation(
          parent: _k,
          curve: const Interval(0, 0.45, curve: Curves.easeIn),
        ),
      );

  static const _sabit = AlwaysStoppedAnimation<double>(1);
  static const _sabitKayma = AlwaysStoppedAnimation<Offset>(Offset.zero);

  @override
  void initState() {
    super.initState();
    _k.addStatusListener((d) {
      if (d == AnimationStatus.completed && _onceki != null) {
        setState(() => _onceki = null);
      }
    });
  }

  @override
  void didUpdateWidget(SekmeKabi eski) {
    super.didUpdateWidget(eski);
    if (eski.seciliIndex != widget.seciliIndex) {
      _onceki = eski.seciliIndex;
      // Erişilebilirlik ayarında "hareketi azalt" açıksa animasyonsuz geç.
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _k.value = 1;
        _onceki = null;
      } else {
        _k.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _k.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cocuklar = <Widget>[];
    // Eski sekme altta, yeni sekme üstte çizilir.
    final sira = [
      for (var i = 0; i < widget.sekmeler.length; i++)
        if (i != widget.seciliIndex) i,
      widget.seciliIndex,
    ];
    for (var i = 0; i < widget.sekmeler.length; i++) {
      final secili = i == widget.seciliIndex;
      final cikan = i == _onceki;
      cocuklar.add(
        _Sekme(
          key: ValueKey(i),
          gorunur: secili || cikan,
          etkin: secili,
          opaklik: secili ? _girisOpak : (cikan ? _cikisOpak : _sabit),
          kayma: secili ? _girisKayma : _sabitKayma,
          child: widget.sekmeler[i],
        ),
      );
    }
    // Sıra değişse de anahtarlar sayesinde sayfalar yeniden kurulmaz.
    return Stack(
      fit: StackFit.expand,
      children: [for (final i in sira) cocuklar[i]],
    );
  }
}

class _Sekme extends StatelessWidget {
  const _Sekme({
    super.key,
    required this.gorunur,
    required this.etkin,
    required this.opaklik,
    required this.kayma,
    required this.child,
  });

  final bool gorunur;
  final bool etkin;
  final Animation<double> opaklik;
  final Animation<Offset> kayma;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: !gorunur,
      child: TickerMode(
        enabled: etkin,
        child: IgnorePointer(
          ignoring: !etkin,
          child: FadeTransition(
            opacity: opaklik,
            child: SlideTransition(
              position: kayma,
              child: RepaintBoundary(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
