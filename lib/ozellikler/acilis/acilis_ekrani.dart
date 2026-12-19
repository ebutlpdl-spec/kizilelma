import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logo.dart';

/// Açılış ekranı (Android): logo + "Kızılelma" + slogan. Web'de bunun yerine
/// index.html'deki açılış ekranı görünür.
class AcilisEkrani extends StatefulWidget {
  const AcilisEkrani({super.key});

  @override
  State<AcilisEkrani> createState() => _AcilisEkraniState();
}

class _AcilisEkraniState extends State<AcilisEkrani> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted) context.go('/ana');
    });
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: LogoBasligi()));
}
