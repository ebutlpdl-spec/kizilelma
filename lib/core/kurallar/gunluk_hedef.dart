/// Günlük hedef (kullanıcının isteğiyle "günlük minimum"un yerine geldi).
///
/// - Ayarlar'daki değer en az hedeftir: o günün hedefi bundan küçük olamaz.
/// - Her günün hedefi ayrı saklanır. Hedef yazılmamış günde en az hedef geçerlidir.
/// - En az hedef değişince geçmiş günler eski değerle sayılmaya devam eder.
/// - Çalışma serisi o günün hedefine göre artar.
library;

import 'dart:convert';

import '../zaman.dart';

/// Bir gün için yazılabilecek en büyük hedef (16 saat).
const hedefEnCokDk = 16 * 60;

/// Hedef 15 dakikalık adımlarla seçilir.
const hedefAdimDk = 15;

/// O gün geçerli olan en az hedef. [gecmis]: gün → o güne kadar (o gün dahil)
/// geçerli olan değer. Son kayıttan sonraki günlerde [enAzDk] geçerlidir.
int gununEnAzi(String gun, Map<String, int> gecmis, int enAzDk) {
  String? son;
  for (final g in gecmis.keys) {
    if (g.compareTo(gun) >= 0 && (son == null || g.compareTo(son) < 0)) son = g;
  }
  return son == null ? enAzDk : gecmis[son]!;
}

/// En az hedef bugün [eskiDk] iken değişti: dün ve öncesi eski değerde kalır.
/// Aynı gün içindeki ikinci değişiklik geçmişi bozmaz.
Map<String, int> enAzGecmisineEkle(
  Map<String, int> gecmis,
  String bugun,
  int eskiDk,
) {
  final dun = gunEkle(bugun, -1);
  return gecmis.containsKey(dun) ? gecmis : {...gecmis, dun: eskiDk};
}

/// Ayarlarda saklanan metinden geçmişi okur; bozuksa boş sayar.
Map<String, int> enAzGecmisiCoz(String? metin) {
  if (metin == null || metin.isEmpty) return const {};
  try {
    return {
      for (final e in (jsonDecode(metin) as Map<String, dynamic>).entries)
        if (e.value case final num v) e.key: v.toInt(),
    };
  } catch (_) {
    return const {};
  }
}

/// O günün hedefi: yazılmışsa o, yoksa o gün geçerli olan en az hedef.
int gununHedefi(
  String gun,
  Map<String, int> hedefler,
  int enAzDk, [
  Map<String, int> gecmis = const {},
]) => hedefler[gun] ?? gununEnAzi(gun, gecmis, enAzDk);

/// Bir değeri izin verilen aralığa çeker: en az hedeften küçük, 16 saatten
/// büyük olamaz.
int hedefSinirla(int dk, int enAzDk) {
  final alt = enAzDk < hedefAdimDk ? hedefAdimDk : enAzDk;
  if (dk < alt) return alt;
  if (dk > hedefEnCokDk) return hedefEnCokDk;
  return dk;
}

/// Hedef seçici açılınca gösterilecek değer: bugün yazılmışsa o; yoksa
/// bugünden önceki en yakın günün hedefi; o da yoksa en az hedef.
int onerilenHedef(String bugun, Map<String, int> hedefler, int enAzDk) {
  final b = hedefler[bugun];
  if (b != null) return hedefSinirla(b, enAzDk);
  String? son;
  for (final g in hedefler.keys) {
    if (g.compareTo(bugun) < 0 && (son == null || g.compareTo(son) > 0)) {
      son = g;
    }
  }
  return hedefSinirla(son == null ? enAzDk : hedefler[son]!, enAzDk);
}

/// Hedefi tutturulan günler: o günkü süre (dakika) o günün hedefine ulaştıysa.
Set<String> hedefTamamGunler(
  Map<String, int> gunlukDk,
  Map<String, int> hedefler,
  int enAzDk, [
  Map<String, int> gecmis = const {},
]) => {
  for (final e in gunlukDk.entries)
    if (gununHedefi(e.key, hedefler, enAzDk, gecmis) case final h
        when h > 0 && e.value >= h)
      e.key,
};
