/// Günlük hedef (kullanıcının isteğiyle "günlük minimum"un yerine geldi).
///
/// - Ayarlar'daki değer en az hedeftir: o günün hedefi bundan küçük olamaz.
/// - Her günün hedefi ayrı saklanır. Hedef yazılmamış günde en az hedef geçerlidir.
/// - Çalışma serisi o günün hedefine göre artar.
library;

/// Bir gün için yazılabilecek en büyük hedef (16 saat).
const hedefEnCokDk = 16 * 60;

/// Hedef 15 dakikalık adımlarla seçilir.
const hedefAdimDk = 15;

/// O günün hedefi: yazılmışsa o, yoksa en az hedef.
int gununHedefi(String gun, Map<String, int> hedefler, int enAzDk) =>
    hedefler[gun] ?? enAzDk;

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
  int enAzDk,
) => {
  for (final e in gunlukDk.entries)
    if (gununHedefi(e.key, hedefler, enAzDk) case final h
        when h > 0 && e.value >= h)
      e.key,
};
