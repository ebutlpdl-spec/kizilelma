import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/bicim.dart';
import '../../core/logo.dart';
import '../../core/ortam.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../servisler/web_push.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/senkron.dart';
import '../ortak/bilesenler.dart';

/// Hesap: giriş, kayıt, senkron durumu, çıkış ve hesabı silme.
/// Sunucu (Supabase) bağlı değilse sadece açıklama gösterir.
class HesapEkrani extends ConsumerWidget {
  const HesapEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget govde;
    if (!supabaseHazir) {
      govde = const _BagliDegil();
    } else {
      final oturum = ref.watch(oturumProvider);
      govde = switch (oturum) {
        AsyncData(value: final s?) => _HesapBilgisi(kullanici: s.user),
        AsyncData() => const _GirisFormu(),
        AsyncError() => const _GirisFormu(),
        _ => const Center(child: CircularProgressIndicator()),
      };
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Hesap')),
      body: SafeArea(top: false, child: govde),
    );
  }
}

class _BagliDegil extends StatelessWidget {
  const _BagliDegil();

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final baslatilamadi = Ortam.hesapBagli;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 12),
        const Center(child: LogoBasligi(boyut: 88)),
        const SizedBox(height: 28),
        Kutu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Symbols.cloud_off),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      baslatilamadi
                          ? 'Sunucuya bağlanılamadı'
                          : 'Hesap henüz bağlı değil',
                      style: context.yazi.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                baslatilamadi
                    ? 'Uygulama sunucuyu başlatamadı. İnternet bağlantını kontrol edip uygulamayı yeniden aç.'
                    : 'Hesap, cihazlar arası senkron ve oda; sunucu (Supabase) kurulunca açılır. '
                          'Kurulum rehberinin 5. ve 6. bölümü bunu anlatıyor.',
                style: ikincil,
              ),
              const SizedBox(height: 12),
              Text(
                'Şimdilik bütün kayıtların bu cihazda duruyor ve uygulama tam çalışıyor. '
                'Yedek almak için: Ayarlar > Verilerimi dışa aktar.',
                style: ikincil,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ GİRİŞ

class _GirisFormu extends ConsumerStatefulWidget {
  const _GirisFormu();

  @override
  ConsumerState<_GirisFormu> createState() => _GirisFormuState();
}

class _GirisFormuState extends ConsumerState<_GirisFormu> {
  final _form = GlobalKey<FormState>();
  final _ad = TextEditingController();
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  bool _kayit = false;
  bool _sifreGizli = true;
  bool _bekliyor = false;
  String? _hata;
  String? _bilgi;

  @override
  void dispose() {
    _ad.dispose();
    _eposta.dispose();
    _sifre.dispose();
    super.dispose();
  }

  GoTrueClient get _auth => Supabase.instance.client.auth;

  Future<void> _gonder() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _bekliyor = true;
      _hata = null;
      _bilgi = null;
    });
    final db = ref.read(veritabaniProvider);
    try {
      final onceki = await db.ayarOku(AyarAnahtari.kullaniciId);
      final eposta = _eposta.text.trim();
      final AuthResponse c;
      if (_kayit) {
        c = await _auth.signUp(
          email: eposta,
          password: _sifre.text,
          data: {'ad': _ad.text.trim()},
        );
        if (c.session == null) {
          setState(
            () => _bilgi =
                'Hesap oluşturuldu. $eposta adresine gelen onay bağlantısına dokun, sonra burada giriş yap.',
          );
          return;
        }
      } else {
        c = await _auth.signInWithPassword(
          email: eposta,
          password: _sifre.text,
        );
      }
      final yeni = c.user?.id;
      if (yeni != null && onceki != null && onceki != yeni && mounted) {
        await hesapDegisti(context, ref);
      }
    } catch (e) {
      if (mounted) setState(() => _hata = hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  Future<void> _sifremiUnuttum() async {
    final eposta = _eposta.text.trim();
    if (!kIsWeb) {
      // Sıfırlama bağlantısı web sürümünü açar; şifre orada yenilenir.
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Şifremi unuttum'),
          content: Text(
            Ortam.webAdresi.isEmpty
                ? 'Şifre sıfırlama web sürümünden yapılır. Web sürümünü aç, Ayarlar > Hesap > Şifremi unuttum.'
                : 'Şifre sıfırlama web sürümünden yapılır. Tarayıcıda ${Ortam.webAdresi} adresini aç, '
                      'Ayarlar > Hesap > Şifremi unuttum. Yeni şifreyle buradan giriş yaparsın.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
      return;
    }
    if (!eposta.contains('@')) {
      setState(() => _hata = 'Önce e-posta adresini yaz.');
      return;
    }
    setState(() {
      _bekliyor = true;
      _hata = null;
    });
    try {
      final donus = Ortam.webAdresi.isNotEmpty
          ? Ortam.webAdresi
          : Uri.base.toString();
      await _auth.resetPasswordForEmail(eposta, redirectTo: donus);
      setState(
        () => _bilgi =
            '$eposta adresine bir bağlantı gönderildi. Bağlantıya dokununca giriş yapılmış olur; '
            'sonra Ayarlar > Hesap > Şifreyi değiştir.',
      );
    } catch (e) {
      setState(() => _hata = hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Form(
      key: _form,
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            const Center(child: LogoBasligi(boyut: 88)),
            const SizedBox(height: 24),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Giriş yap')),
                ButtonSegment(value: true, label: Text('Kayıt ol')),
              ],
              selected: {_kayit},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _kayit = s.first;
                _hata = null;
                _bilgi = null;
              }),
            ),
            const SizedBox(height: 16),
            if (_kayit) ...[
              TextFormField(
                controller: _ad,
                decoration: const InputDecoration(
                  labelText: 'Adın',
                  helperText: 'Odada arkadaşların bu adı görür.',
                ),
                textInputAction: TextInputAction.next,
                maxLength: 40,
                autofillHints: const [AutofillHints.givenName],
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Adını yaz.' : null,
              ),
              const SizedBox(height: 8),
            ],
            TextFormField(
              controller: _eposta,
              decoration: const InputDecoration(labelText: 'E-posta'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              validator: (v) {
                final s = (v ?? '').trim();
                if (s.isEmpty) return 'E-posta adresini yaz.';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
                  return 'E-posta adresi geçersiz görünüyor.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sifre,
              decoration: InputDecoration(
                labelText: 'Şifre',
                helperText: _kayit ? 'En az 8 karakter.' : null,
                suffixIcon: IconButton(
                  tooltip: _sifreGizli ? 'Şifreyi göster' : 'Şifreyi gizle',
                  icon: Icon(
                    _sifreGizli ? Symbols.visibility : Symbols.visibility_off,
                  ),
                  onPressed: () => setState(() => _sifreGizli = !_sifreGizli),
                ),
              ),
              obscureText: _sifreGizli,
              autofillHints: [
                _kayit ? AutofillHints.newPassword : AutofillHints.password,
              ],
              onFieldSubmitted: (_) => _gonder(),
              validator: (v) {
                final s = v ?? '';
                if (s.isEmpty) return 'Şifreni yaz.';
                if (_kayit && s.length < 8) {
                  return 'Şifre en az 8 karakter olmalı.';
                }
                return null;
              },
            ),
            if (_hata != null) ...[
              const SizedBox(height: 16),
              _Uyari(metin: _hata!, hata: true),
            ],
            if (_bilgi != null) ...[
              const SizedBox(height: 16),
              _Uyari(metin: _bilgi!),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _bekliyor ? null : _gonder,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: _bekliyor
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(_kayit ? 'Kayıt ol' : 'Giriş yap'),
            ),
            if (!_kayit) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _bekliyor ? null : _sifremiUnuttum,
                  child: const Text('Şifremi unuttum'),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Hesap; kayıtlarını başka cihaza taşımak ve odaya katılmak için. '
              'Hesap olmadan da uygulama bu cihazda tam çalışır. '
              'Soru sayıların, netlerin, defterlerin ve uyku saatlerin odada hiç görünmez.',
              style: ikincil,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bu cihazda başka bir hesabın verileri varken giriş yapıldı.
/// Kişi seçer: cihazdaki verileri sil ya da bu hesaba ekle; vazgeçerse çıkış yapılır.
Future<void> hesapDegisti(BuildContext context, WidgetRef ref) async {
  final secim = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      title: const Text('Bu cihazda başka bir hesabın verileri var'),
      content: const Text(
        'Bu telefondaki kayıtlar daha önce başka bir hesapla kullanıldı. Ne yapılsın?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, 'vazgec'),
          child: const Text('Vazgeç'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, 'sil'),
          child: const Text('Cihazdakileri sil'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, 'ekle'),
          child: const Text('Bu hesaba ekle'),
        ),
      ],
    ),
  );
  final db = ref.read(veritabaniProvider);
  switch (secim) {
    case 'sil':
      await cihazVerileriniSil(db);
    case 'ekle':
      await Senkron.hepsiniKirlet(db);
      await db.ayarSil(AyarAnahtari.kullaniciId);
    default:
      await Supabase.instance.client.auth.signOut();
      return;
  }
  // Kimlik silindi: senkron "ilk bağlantı" olarak başlar.
  ref.read(senkronIstegiProvider.notifier).iste();
}

class _Uyari extends StatelessWidget {
  const _Uyari({required this.metin, this.hata = false});
  final String metin;
  final bool hata;

  @override
  Widget build(BuildContext context) {
    final r = hata ? context.renk.error : context.renk.primary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: r.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: r.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(hata ? Symbols.error : Symbols.info, color: r, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(metin, style: context.yazi.bodyMedium)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ GİRİŞ YAPILMIŞ

class _HesapBilgisi extends ConsumerStatefulWidget {
  const _HesapBilgisi({required this.kullanici});
  final User kullanici;

  @override
  ConsumerState<_HesapBilgisi> createState() => _HesapBilgisiState();
}

class _HesapBilgisiState extends ConsumerState<_HesapBilgisi> {
  String? _ad;
  bool _bekliyor = false;

  SupabaseClient get _c => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _ad = widget.kullanici.userMetadata?['ad'] as String?;
    _adiYukle();
  }

  Future<void> _adiYukle() async {
    try {
      final r = await _c
          .from('profiller')
          .select('ad')
          .eq('id', widget.kullanici.id)
          .maybeSingle();
      if (mounted && r != null) setState(() => _ad = r['ad'] as String?);
    } catch (_) {
      // İnternet yoksa e-postadaki ad gösterilir.
    }
  }

  Future<void> _adDegistir() async {
    final k = TextEditingController(text: _ad ?? '');
    final yeni = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Odada görünen ad'),
        content: TextField(
          controller: k,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Ad'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, k.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    k.dispose();
    if (yeni == null || yeni.isEmpty || !mounted) return;
    try {
      await _c
          .from('profiller')
          .update({'ad': yeni})
          .eq('id', widget.kullanici.id);
      setState(() => _ad = yeni);
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    }
  }

  Future<void> _sifreDegistir() async {
    final k = TextEditingController();
    final yeni = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Şifreyi değiştir'),
        content: TextField(
          controller: k,
          autofocus: true,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Yeni şifre',
            helperText: 'En az 8 karakter.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, k.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    k.dispose();
    if (yeni == null || !mounted) return;
    if (yeni.length < 8) {
      bilgiVer(context, 'Şifre en az 8 karakter olmalı.');
      return;
    }
    try {
      await _c.auth.updateUser(UserAttributes(password: yeni));
      if (mounted) bilgiVer(context, 'Şifren değişti.');
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    }
  }

  Future<void> _cikis() async {
    final secim = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hesaptan çık'),
        content: const Text(
          'Bu telefondaki kayıtlar kalsın mı? Silersen kayıtların sunucuda durur; '
          'tekrar giriş yapınca geri gelir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, 'sil'),
            child: const Text('Sil ve çık'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, 'kalsin'),
            child: const Text('Kalsın, çık'),
          ),
        ],
      ),
    );
    if (secim == null || !mounted) return;
    setState(() => _bekliyor = true);
    final db = ref.read(veritabaniProvider);
    final depo = ref.read(uzakDepoProvider);
    try {
      if (secim == 'sil') {
        // Silmeden önce gönderilmemiş kayıt kalmasın.
        var gitti = true;
        try {
          if (depo != null) await Senkron(db, depo).gonder();
        } catch (_) {
          gitti = false;
        }
        if (!gitti && mounted) {
          final yine = await onayIste(
            context,
            'Gönderilemeyen kayıtlar var',
            'İnternet olmadığı için bazı kayıtlar sunucuya gitmemiş olabilir. Silersen bunlar kaybolur.',
            evet: 'Yine de sil',
          );
          if (!yine) return;
        }
      }
      if (depo != null) {
        try {
          await depo.durumYaz({
            'su_an_ders': null,
            'seans_baslangic': null,
            'seans_bitis': null,
            'ortak_seans_id': null,
          });
        } catch (_) {}
      }
      // Web bildirimi: çıkış yapan kişinin bildirimleri bu cihaza gitmesin.
      if (kIsWeb && depo != null) {
        try {
          final adres = await pushMevcutAdres();
          if (adres != null) await depo.pushBirak(adres);
        } catch (_) {}
        await db.ayarBayrak(AyarAnahtari.pushAcik, false);
      }
      await _c.auth.signOut();
      if (secim == 'sil') await cihazVerileriniSil(db);
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  Future<void> _hesabiSil() async {
    final evet = await onayIste(
      context,
      'Hesabımı sil',
      'Hesabın, sunucudaki bütün kayıtların, fotoğrafların ve oda üyeliklerin kalıcı olarak silinir. '
          'Bu geri alınamaz. Bu telefondaki kayıtlar silinmez.',
      evet: 'Hesabımı sil',
    );
    if (!evet || !mounted) return;
    setState(() => _bekliyor = true);
    final uid = widget.kullanici.id;
    try {
      // Fotoğraflar önce silinir (veritabanı fonksiyonu dosyalara dokunamaz).
      final alan = _c.storage.from('fotograflar');
      while (true) {
        final l = await alan.list(
          path: uid,
          searchOptions: const SearchOptions(limit: 100),
        );
        if (l.isEmpty) break;
        await alan.remove([for (final f in l) '$uid/${f.name}']);
        if (l.length < 100) break;
      }
      await _c.rpc<void>('hesabimi_sil');
      final db = ref.read(veritabaniProvider);
      await db.ayarSil(AyarAnahtari.kullaniciId);
      await Senkron.hepsiniKirlet(db);
      try {
        await _c.auth.signOut();
      } catch (_) {}
      if (mounted) {
        bilgiVer(context, 'Hesabın silindi. Kayıtların bu telefonda duruyor.');
      }
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    } finally {
      if (mounted) setState(() => _bekliyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final durum = ref.watch(senkronDurumuProvider);
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final String durumMetni;
    final IconData durumIkonu;
    Color? durumRengi;
    if (durum.calisiyor) {
      durumMetni = 'Senkronize ediliyor…';
      durumIkonu = Symbols.sync;
    } else if (durum.hata != null) {
      durumMetni = durum.hata!;
      durumIkonu = Symbols.sync_problem;
      durumRengi = Renkler.turuncu;
    } else if (durum.sonBasari != null) {
      durumMetni = 'Son senkron: ${saatYaz(durum.sonBasari!)}';
      durumIkonu = Symbols.cloud_done;
      durumRengi = Renkler.yesil;
    } else {
      durumMetni = 'Henüz senkronize edilmedi';
      durumIkonu = Symbols.cloud;
    }
    return AbsorbPointer(
      absorbing: _bekliyor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Symbols.account_circle),
                  title: Text(_ad ?? 'Adsız'),
                  subtitle: const Text('Odada görünen ad'),
                  trailing: const Icon(Symbols.edit),
                  onTap: _adDegistir,
                ),
                ListTile(
                  leading: const Icon(Symbols.mail),
                  title: Text(widget.kullanici.email ?? ''),
                  subtitle: const Text('Sadece sen görürsün'),
                ),
              ],
            ),
          ),
          const Baslik('Senkronizasyon'),
          Kutu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(durumIkonu, color: durumRengi),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(durumMetni, style: context.yazi.bodyLarge),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(switch (ref.watch(bekleyenKayitProvider).value) {
                  null => 'Kayıtların önce bu telefona yazılır; internet olunca arka planda sunucuya gider.',
                  0 => 'Bu telefondaki bütün kayıtlar sunucuda. Diğer cihazların da senkronize olunca aynısını gösterir.',
                  final n =>
                    'Sunucuya gönderilmeyi bekleyen $n kayıt var. Bunlar diğer cihazlarda ve odada henüz görünmez.',
                }, style: ikincil),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: durum.calisiyor
                      ? null
                      : () => ref.read(senkronIstegiProvider.notifier).iste(),
                  icon: const Icon(Symbols.sync),
                  label: const Text('Şimdi senkronize et'),
                ),
              ],
            ),
          ),
          const Baslik('Hesap'),
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Symbols.key),
                  title: const Text('Şifreyi değiştir'),
                  onTap: _sifreDegistir,
                ),
                ListTile(
                  leading: const Icon(Symbols.logout),
                  title: const Text('Hesaptan çık'),
                  onTap: _cikis,
                ),
                ListTile(
                  leading: Icon(
                    Symbols.delete_forever,
                    color: context.renk.error,
                  ),
                  title: Text(
                    'Hesabımı sil',
                    style: TextStyle(color: context.renk.error),
                  ),
                  subtitle: const Text(
                    'Sunucudaki her şey kalıcı olarak silinir',
                  ),
                  onTap: _hesabiSil,
                ),
              ],
            ),
          ),
          if (_bekliyor) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
