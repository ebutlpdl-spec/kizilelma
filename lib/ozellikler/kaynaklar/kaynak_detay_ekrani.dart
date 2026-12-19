import 'package:material_ui/material_ui.dart';

class KaynakDetayEkrani extends StatelessWidget {
  const KaynakDetayEkrani({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: const Center(child: Text('Hazırlanıyor')));
}
