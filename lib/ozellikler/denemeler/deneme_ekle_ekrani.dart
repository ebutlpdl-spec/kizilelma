import 'package:material_ui/material_ui.dart';

class DenemeEkleEkrani extends StatelessWidget {
  const DenemeEkleEkrani({super.key, required this.tur, required this.alan});
  final String tur;
  final String alan;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(), body: const Center(child: Text('Hazırlanıyor')));
}
