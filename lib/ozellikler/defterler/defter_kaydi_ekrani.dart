import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/kurallar/aralikli_tekrar.dart';
import '../../core/tema.dart';
import '../../servisler/foto.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../kaynaklar/kaynak_islemleri.dart';
import '../ortak/bilesenler.dart';
import '../ortak/secici.dart';
import 'defter_islemleri.dart';
import 'klasor_bilesenleri.dart';

/// Defter kaydı ekleme / düzenleme.
class DefterKaydiEkrani extends ConsumerStatefulWidget {
  const DefterKaydiEkrani({
    super.key,
    required this.defter,
    this.id,
    this.alan,
    this.ders,
    this.konu,
    this.kaynakId,
    this.klasorId,
  });
  final String defter;
  final String? id;
  final String? alan;
  final String? ders;
  final String? konu;
  final String? kaynakId;

  /// Yeni kayıt hangi klasöre eklensin (defterde açık olan klasör).
  final String? klasorId;

  @override
  ConsumerState<DefterKaydiEkrani> createState() => _DefterKaydiEkraniState();
}

class _DefterKaydiEkraniState extends ConsumerState<DefterKaydiEkrani> {
  late String _defter = widget.defter;
  late String _alan = widget.alan ?? 'TYT';
  late String? _ders = widget.ders;
  late String? _konu = widget.konu;
  late String? _kaynakId = widget.kaynakId;
  late String? _klasorId = widget.klasorId;
  final _yer = TextEditingController();
  final _not = TextEditingController();
  String? _hataTuru;
  String? _etiket;
  int? _zorluk;
  Uint8List? _foto;
  bool _fotoDegisti = false;
  bool _isleniyor = false;
  DefterKaydi? _eski;
  int _eklenen = 0;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _yukle();
  }

  Future<void> _yukle() async {
    final db = ref.read(veritabaniProvider);
    final k = await (db.select(
      db.defterKayitlari,
    )..where((t) => t.id.equals(widget.id!))).getSingleOrNull();
    if (k == null || !mounted) return;
    final foto = k.fotoVar ? await ref.read(fotoProvider(k.id).future) : null;
    if (!mounted) return;
    setState(() {
      _eski = k;
      _defter = k.defter;
      _ders = k.ders;
      _konu = k.konu;
      _kaynakId = k.kaynakId;
      _klasorId = k.klasorId;
      _yer.text = k.yer ?? '';
      _not.text = k.notMetni ?? '';
      _hataTuru = k.hataTuru;
      _etiket = k.etiket;
      _zorluk = k.zorluk;
      _foto = foto;
      if (_ders != null &&
          !dersler('TYT').contains(_ders) &&
          dersler('AYT').contains(_ders)) {
        _alan = 'AYT';
      }
    });
  }

  @override
  void dispose() {
    _yer.dispose();
    _not.dispose();
    super.dispose();
  }

  Future<void> _fotoAl(ImageSource kaynak) async {
    try {
      final x = await ImagePicker().pickImage(
        source: kaynak,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (x == null) return;
      setState(() => _isleniyor = true);
      final ham = await x.readAsBytes();
      final kucuk = fotoKucult(ham);
      if (!mounted) return;
      if (kucuk == null) {
        bilgiVer(context, 'Bu fotoğraf açılamadı. Başka bir fotoğraf dene.');
      } else {
        setState(() {
          _foto = kucuk;
          _fotoDegisti = true;
        });
      }
    } catch (_) {
      if (mounted) {
        bilgiVer(
          context,
          'Fotoğraf alınamadı. Kamera ya da galeri izni verilmemiş olabilir.',
        );
      }
    } finally {
      if (mounted) setState(() => _isleniyor = false);
    }
  }

  Future<bool> _kaydet() async {
    if (_foto == null && _not.text.trim().isEmpty && _ders == null) {
      bilgiVer(context, 'En azından ders seç, not yaz ya da fotoğraf ekle.');
      return false;
    }
    final db = ref.read(veritabaniProvider);
    final bugun = ref.read(bugunProvider);
    final id = _eski?.id ?? yeniId();
    final yeniYanlis =
        _defter == 'yanlislar' &&
        (_eski == null || _eski!.defter != 'yanlislar');
    final tekrar = ilkTekrar(bugun);
    String? bos(String s) => s.trim().isEmpty ? null : s.trim();
    await db.transaction(() async {
      await db.defterKaydet(
        DefterKayitlariCompanion(
          id: Value(id),
          defter: Value(_defter),
          ders: Value(_ders),
          konu: Value(_konu),
          // Düzenlenen kayıt kendi müfredatını korur; yeni kayıt ayardakini alır.
          mufredat: Value(
            _eski?.mufredat ?? ref.read(ayarProvider).mufredat.kod,
          ),
          kaynakId: Value(_kaynakId),
          klasorId: Value(_klasorId),
          yer: Value(bos(_yer.text)),
          notMetni: Value(bos(_not.text)),
          hataTuru: Value(_defter == 'yanlislar' ? _hataTuru : null),
          etiket: Value(_defter == 'iyi_sorular' ? _etiket : null),
          zorluk: Value(_defter == 'iyi_sorular' ? _zorluk : null),
          fotoVar: Value(_foto != null),
          tekrarAsama: Value(
            yeniYanlis ? tekrar.asama : (_eski?.tekrarAsama ?? 0),
          ),
          tekrarTarihi: Value(
            yeniYanlis
                ? tekrar.tarih
                : (_defter == 'yanlislar' ? _eski?.tekrarTarihi : null),
          ),
          olusturuldu: Value(_eski?.olusturuldu ?? simdi()),
        ),
      );
      if (_fotoDegisti) await db.fotoKaydet(id, _foto);
    });
    ref.invalidate(fotoProvider(id));
    return true;
  }

  Widget _klasorSatiri() {
    final agac = ref.watch(klasorAgaciProvider(_defter));
    final yol = agac.yolMetni(agac.gecerli(_klasorId));
    return Kutu(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Symbols.folder, fill: yol.isEmpty ? 0 : 1),
        title: const Text('Klasör'),
        subtitle: Text(
          yol.isEmpty
              ? '${defterTuru(_defter).ad} ana sayfası (klasörsüz)'
              : yol,
        ),
        trailing: const Icon(Symbols.chevron_right),
        onTap: () async {
          final h = await klasorSec(
            context,
            defter: _defter,
            baslik: 'Kaydın klasörü',
            eylem: 'Bu klasöre koy',
            baslangic: _klasorId,
          );
          if (h == null || !mounted) return;
          setState(() => _klasorId = h.isEmpty ? null : h);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kaynakAdlari = ref.watch(kaynakAdlariProvider);
    final yeni = widget.id == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(yeni ? 'Yeni kayıt' : 'Kaydı düzenle'),
        actions: [
          if ((_eski == null &&
                  ref.watch(ayarProvider).mufredat == Mufredat.maarif) ||
              _eski?.mufredat == Mufredat.maarif.kod)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Center(child: MaarifRozeti()),
            ),
          if (!yeni)
            IconButton(
              tooltip: 'Sil',
              icon: const Icon(Symbols.delete),
              onPressed: () async {
                if (!await onayIste(
                  context,
                  'Kayıt silinsin mi?',
                  'Bu kayıt ve fotoğrafı silinir.',
                )) {
                  return;
                }
                await ref.read(veritabaniProvider).defterSil(widget.id!);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          SecimCipleri<String>(
            secenekler: [for (final d in defterTurleri) d.kod],
            secili: _defter,
            // Klasörler deftere özel: defter değişince klasör sıfırlanır.
            secildi: (v) => setState(() {
              if (v != _defter) _klasorId = null;
              _defter = v;
            }),
            yazi: (v) => defterTuru(v).ad,
          ),
          const SizedBox(height: 8),
          _klasorSatiri(),
          if (_eklenen > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Bu oturumda $_eklenen kayıt eklendi.',
                style: context.yazi.bodySmall?.copyWith(
                  color: context.renk.tertiary,
                ),
              ),
            ),
          const SizedBox(height: 8),
          _fotoAlani(),
          const SizedBox(height: 8),
          Kutu(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'TYT', label: Text('TYT')),
                    ButtonSegment(value: 'AYT', label: Text('AYT')),
                  ],
                  selected: {_alan},
                  onSelectionChanged: (s) => setState(() => _alan = s.first),
                ),
                SecimSatiri(
                  etiket: 'Ders',
                  deger: _ders,
                  ikon: Symbols.school,
                  onTap: () async {
                    final d = await listedenSec(
                      context,
                      baslik: 'Ders',
                      secenekler: dersler(_alan),
                      secili: _ders,
                    );
                    if (d != null) {
                      setState(() {
                        if (d != _ders) _konu = null;
                        _ders = d;
                      });
                    }
                  },
                ),
                SecimSatiri(
                  etiket: 'Konu',
                  deger: _konu,
                  ikon: Symbols.topic,
                  onTap: () async {
                    if (_ders == null) {
                      bilgiVer(context, 'Önce ders seç.');
                      return;
                    }
                    final m = _eski == null
                        ? ref.read(ayarProvider).mufredat
                        : Mufredat.koddan(_eski!.mufredat);
                    final maarif = m == Mufredat.maarif;
                    final k = await listedenSec(
                      context,
                      baslik: '$_ders konuları',
                      secenekler: konular(_alan, _ders!, mufredat: m),
                      secili: _konu,
                      serbestYazi: true,
                      maarif: maarif && maarifListesiVar(_alan, _ders!),
                      olmayanlar: maarif
                          ? maarifteOlmayanlar(_alan, _ders!)
                          : const [],
                    );
                    if (k != null) setState(() => _konu = k);
                  },
                ),
                SecimSatiri(
                  etiket: 'Kaynak',
                  deger: _kaynakId == null
                      ? null
                      : (kaynakAdlari[_kaynakId] ?? 'Silinmiş kaynak'),
                  ikon: Symbols.book_2,
                  onTap: () async {
                    final k = await kaynakSec(context, ref, secili: _kaynakId);
                    if (k != null) {
                      setState(() => _kaynakId = k.isEmpty ? null : k);
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: _yer,
                    decoration: const InputDecoration(
                      labelText: 'Kaynaktaki yeri',
                      hintText: 's. 142 / 7  ya da  Deneme 5 · soru 12',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_defter == 'yanlislar') ...[
            const Baslik('Hata türü'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final h in hataTurleri)
                  ChoiceChip(
                    label: Text(h),
                    selected: _hataTuru == h,
                    onSelected: (v) => setState(() => _hataTuru = v ? h : null),
                  ),
              ],
            ),
            if (_eski != null) ...[
              const SizedBox(height: 8),
              Text(
                _eski!.tekrarAsama >= tekrarTamam
                    ? 'Aralıklı tekrar tamamlandı.'
                    : _eski!.tekrarTarihi == null
                    ? ''
                    : 'Sıradaki tekrar: ${tarihYaz(_eski!.tekrarTarihi!)} (${_eski!.tekrarAsama + 1}. tekrar)',
                style: context.yazi.bodySmall?.copyWith(
                  color: context.renk.onSurfaceVariant,
                ),
              ),
            ],
          ],
          if (_defter == 'iyi_sorular') ...[
            const Baslik('Etiket'),
            Wrap(
              spacing: 8,
              children: [
                for (final e in iyiSoruEtiketleri.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _etiket == e.key,
                    onSelected: (v) =>
                        setState(() => _etiket = v ? e.key : null),
                  ),
              ],
            ),
            const Baslik('Zorluk'),
            Wrap(
              spacing: 8,
              children: [
                for (var z = 1; z <= 5; z++)
                  ChoiceChip(
                    label: Text('$z'),
                    selected: _zorluk == z,
                    onSelected: (v) => setState(() => _zorluk = v ? z : null),
                  ),
              ],
            ),
          ],
          const Baslik('Not'),
          TextField(
            controller: _not,
            minLines: 3,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'Kısa not: neden yanlış yaptın, doğru çözüm yolu…',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Symbols.check),
            label: const Text('Kaydet'),
            onPressed: _isleniyor
                ? null
                : () async {
                    if (await _kaydet() && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
          ),
          if (yeni) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Symbols.add),
              label: const Text('Kaydet ve yenisini ekle'),
              onPressed: _isleniyor
                  ? null
                  : () async {
                      if (!await _kaydet() || !mounted) return;
                      // Ders, konu ve kaynak kalır; diğerleri temizlenir.
                      setState(() {
                        _eklenen++;
                        _foto = null;
                        _fotoDegisti = false;
                        _yer.clear();
                        _not.clear();
                        _hataTuru = null;
                        _etiket = null;
                        _zorluk = null;
                      });
                    },
            ),
          ],
        ],
      ),
    );
  }

  Widget _fotoAlani() {
    if (_isleniyor) {
      return const Kutu(
        child: SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (_foto != null) {
      return Kutu(
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            GestureDetector(
              onTap: () => fotoTamEkran(context, _foto!),
              child: Image.memory(
                _foto!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton.filledTonal(
                tooltip: 'Fotoğrafı kaldır',
                onPressed: () => setState(() {
                  _foto = null;
                  _fotoDegisti = true;
                }),
                icon: const Icon(Symbols.delete),
              ),
            ),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Symbols.photo_camera),
            label: const Text('Fotoğraf çek'),
            onPressed: () => _fotoAl(ImageSource.camera),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Symbols.photo_library),
            label: const Text('Galeriden seç'),
            onPressed: () => _fotoAl(ImageSource.gallery),
          ),
        ),
      ],
    );
  }
}

/// Fotoğrafı tam ekranda, yakınlaştırılabilir gösterir.
void fotoTamEkran(BuildContext context, Uint8List veri) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (c) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
        body: InteractiveViewer(
          maxScale: 5,
          child: Center(child: Image.memory(veri)),
        ),
      ),
    ),
  );
}
