import 'package:material_ui/material_ui.dart';

class DefterKaydiEkrani extends StatelessWidget {
  const DefterKaydiEkrani({super.key, required this.defter, this.id});
  final String defter;
  final String? id;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: const Center(child: Text('Hazırlanıyor')));
}
