import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/renkler.dart';
import 'core/tema.dart';
import 'ozellikler/acilis/acilis_ekrani.dart';
import 'ozellikler/ana_sayfa/ana_sayfa.dart';
import 'ozellikler/ayarlar/ayarlar_ekrani.dart';
import 'ozellikler/defterler/defter_kaydi_ekrani.dart';
import 'ozellikler/defterler/defterler_ekrani.dart';
import 'ozellikler/defterler/tekrar_ekrani.dart';
import 'ozellikler/denemeler/deneme_ekle_ekrani.dart';
import 'ozellikler/denemeler/denemeler_ekrani.dart';
import 'ozellikler/hesap/hesap_ekrani.dart';
import 'ozellikler/istatistik/istatistik_ekrani.dart';
import 'ozellikler/kabuk/kabuk.dart';
import 'ozellikler/kabuk/arka_plan_isleri.dart';
import 'ozellikler/kabuk/sekme_gecisi.dart';
import 'ozellikler/kaynaklar/kaynak_detay_ekrani.dart';
import 'ozellikler/kaynaklar/kaynaklar_ekrani.dart';
import 'ozellikler/konu_tekrari/konu_tekrari_ekrani.dart';
import 'ozellikler/konu_tekrari/tekrar_plani_ekrani.dart';
import 'ozellikler/konular/konular_ekrani.dart';
import 'ozellikler/oda/oda_ekrani.dart';
import 'ozellikler/odak/odak_ekrani.dart';
import 'ozellikler/soru_kaydi/soru_kaydi_ekrani.dart';
import 'ozellikler/takvim/kayan_gorevler_ekrani.dart';
import 'ozellikler/takvim/programlar_ekrani.dart';
import 'ozellikler/takvim/takvim_ekrani.dart';
import 'ozellikler/uyku/uyku_ekrani.dart';
import 'servisler/web_kabugu.dart';
import 'veri/saglayicilar.dart';

final _kokAnahtar = GlobalKey<NavigatorState>();

/// Sayfa geçişleri (go_router). Alt menüdeki dört sekme StatefulShellRoute ile
/// durumunu korur: sekme değişince sayfalar baştan kurulmaz, SekmeKabi geçişi
/// yumuşak bir solma ve kaymayla gösterir.
final yonlendiriciProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _kokAnahtar,
    // iPhone ana ekran uygulamasında tarayıcı geçmişine sayfa eklenmez. Eklenirse
    // kenardan kaydırınca önce iOS kendi geçişini, sonra Flutter aynı geçişi bir
    // daha oynatır. Geçmiş boş olunca kaydırmayı Flutter'ın kendi geri hareketi alır.
    routerNeglect: iosAnaEkranUygulamasi,
    // Web'de açılış ekranını index.html gösterir; Flutter doğrudan ana sayfayla başlar.
    initialLocation: kIsWeb ? '/ana' : '/acilis',
    routes: [
      GoRoute(path: '/acilis', builder: (_, _) => const AcilisEkrani()),
      StatefulShellRoute(
        // Açılış ekranından ana sayfaya yumuşak bir solmayla geçilir.
        pageBuilder: (_, d, kabuk) => CustomTransitionPage(
          key: d.pageKey,
          transitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (_, a, _, c) => FadeTransition(
            opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
            child: c,
          ),
          child: AnaKabuk(kabuk: kabuk),
        ),
        navigatorContainerBuilder: (_, kabuk, sekmeler) =>
            SekmeKabi(seciliIndex: kabuk.currentIndex, sekmeler: sekmeler),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/ana', builder: (_, _) => const AnaSayfa()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/takvim', builder: (_, _) => const TakvimEkrani()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/defterler',
                builder: (_, _) => const DefterlerEkrani(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/oda', builder: (_, _) => const OdaEkrani()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/soru',
        parentNavigatorKey: _kokAnahtar,
        // Tam ekran pencere kenardan kaydırarak kapanmaz; iPhone'da kapanabilsin
        // diye orada normal sayfa olarak açılır.
        pageBuilder: (_, _) => MaterialPage(
          fullscreenDialog: !iosAnaEkranUygulamasi,
          child: const SoruKaydiEkrani(),
        ),
      ),
      GoRoute(path: '/odak', builder: (_, _) => const OdakEkrani()),
      GoRoute(
        path: '/kayan-gorevler',
        builder: (_, _) => const KayanGorevlerEkrani(),
      ),
      GoRoute(path: '/programlar', builder: (_, _) => const ProgramlarEkrani()),
      GoRoute(
        path: '/defter-kaydi',
        builder: (_, d) => DefterKaydiEkrani(
          defter: d.uri.queryParameters['defter'] ?? 'yanlislar',
          id: d.uri.queryParameters['id'],
          alan: d.uri.queryParameters['alan'],
          ders: d.uri.queryParameters['ders'],
          konu: d.uri.queryParameters['konu'],
          kaynakId: d.uri.queryParameters['kaynak'],
          klasorId: d.uri.queryParameters['klasor'],
        ),
      ),
      GoRoute(path: '/tekrar', builder: (_, _) => const TekrarEkrani()),
      GoRoute(path: '/kaynaklar', builder: (_, _) => const KaynaklarEkrani()),
      GoRoute(
        path: '/kaynaklar/:id',
        builder: (_, d) => KaynakDetayEkrani(id: d.pathParameters['id']!),
      ),
      GoRoute(path: '/denemeler', builder: (_, _) => const DenemelerEkrani()),
      GoRoute(
        path: '/deneme-ekle',
        builder: (_, d) => DenemeEkleEkrani(
          tur: d.uri.queryParameters['tur'] ?? 'genel',
          alan: d.uri.queryParameters['alan'] ?? 'TYT',
          id: d.uri.queryParameters['id'],
          ders: d.uri.queryParameters['ders'],
        ),
      ),
      GoRoute(path: '/konular', builder: (_, _) => const KonularEkrani()),
      GoRoute(
        path: '/konu-tekrari',
        builder: (_, _) => const KonuTekrariEkrani(),
      ),
      GoRoute(
        path: '/konu-tekrari/:id',
        builder: (_, d) => TekrarPlaniEkrani(tekrarId: d.pathParameters['id']!),
      ),
      GoRoute(path: '/istatistik', builder: (_, _) => const IstatistikEkrani()),
      GoRoute(path: '/uyku', builder: (_, _) => const UykuEkrani()),
      GoRoute(path: '/ayarlar', builder: (_, _) => const AyarlarEkrani()),
      GoRoute(path: '/hesap', builder: (_, _) => const HesapEkrani()),
    ],
  );
});

class KizilelmaUygulamasi extends ConsumerWidget {
  const KizilelmaUygulamasi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayar = ref.watch(ayarProvider);
    // Web: tarayıcının üst çubuğu ve sayfa zemini temayla aynı renkte olsun.
    temaBildir(
      koyu: ayar.koyuMod,
      zeminRengi: (ayar.koyuMod ? Renkler.koyuZemin : Renkler.zemin).toARGB32(),
    );
    return ArkaPlanIsleri(
      child: MaterialApp.router(
        title: 'Kızılelma',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: mesajAnahtari,
        theme: temaOlustur(koyu: false, renk: ayar.temaRengi),
        darkTheme: temaOlustur(koyu: true, renk: ayar.temaRengi),
        themeMode: ayar.koyuMod ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: ref.watch(yonlendiriciProvider),
      ),
    );
  }
}
