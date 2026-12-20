import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ortam.dart';
import '../../veri/hesap.dart';
import '../ortak/bilesenler.dart';

/// Scriptable widget'ları için "widget kodu".
/// Kod; sunucu adresini, herkese açık (anon) anahtarı ve bu hesaba özel
/// rastgele bir belirteci içerir. Belirtecin sunucuda sadece özeti durur.
/// Widget bu kodla SADECE bugünkü süre, hedef, seri ve bugünün görevlerini okur.
String widgetKoduPaketle(String belirtec) {
  final json = jsonEncode({
    'u': Ortam.supabaseUrl,
    'k': Ortam.supabaseAnonKey,
    't': belirtec,
  });
  return base64Url.encode(utf8.encode(json));
}

class WidgetKoduKarti extends ConsumerStatefulWidget {
  const WidgetKoduKarti({super.key});

  @override
  ConsumerState<WidgetKoduKarti> createState() => _WidgetKoduKartiState();
}

class _WidgetKoduKartiState extends ConsumerState<WidgetKoduKarti> {
  bool _bekliyor = false;

  Future<void> _uret() async {
    final depo = ref.read(uzakDepoProvider);
    if (depo == null) {
      bilgiVer(context, 'Önce hesaba giriş yapmalısın.');
      return;
    }
    setState(() => _bekliyor = true);
    try {
      final kod = widgetKoduPaketle(await depo.widgetKoduYenile());
      await Clipboard.setData(ClipboardData(text: kod));
      if (!mounted) return;
      bilgiVer(
        context,
        'Widget kodu kopyalandı. Scriptable\'daki widget\'ın "Parameter" kutusuna yapıştır. Eski kod artık çalışmaz.',
      );
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  Future<void> _iptal() async {
    final depo = ref.read(uzakDepoProvider);
    if (depo == null) return;
    final evet = await onayIste(
      context,
      'Widget kodu iptal edilsin mi?',
      'Bu kodla çalışan widget\'lar veri göstermez. İstediğin zaman yeni kod üretebilirsin.',
      evet: 'İptal et',
    );
    if (!evet) return;
    setState(() => _bekliyor = true);
    try {
      await depo.widgetKoduIptal();
      if (mounted) bilgiVer(context, 'Widget kodu iptal edildi.');
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Kutu(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Symbols.widgets),
            title: const Text('Widget kodu oluştur ve kopyala'),
            subtitle: const Text(
              'Scriptable widget\'ları için. Yeni kod üretince eskisi çalışmaz. Kodu kimseyle paylaşma.',
            ),
            enabled: !_bekliyor,
            onTap: _uret,
          ),
          ListTile(
            leading: const Icon(Symbols.block),
            title: const Text('Widget kodunu iptal et'),
            enabled: !_bekliyor,
            onTap: _iptal,
          ),
        ],
      ),
    );
  }
}
