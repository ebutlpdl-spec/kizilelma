import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/bicim.dart';
import 'package:kizilelma/core/kurallar/aktarma.dart';
import 'package:kizilelma/core/kurallar/aralikli_tekrar.dart';
import 'package:kizilelma/core/kurallar/net.dart';
import 'package:kizilelma/core/kurallar/odak_hesap.dart';
import 'package:kizilelma/core/kurallar/seri.dart';
import 'package:kizilelma/core/kurallar/uyku.dart';
import 'package:kizilelma/core/yks_sayaci.dart';
import 'package:kizilelma/core/zaman.dart';

void main() {
  group('Net hesabı', () {
    test('Net = Doğru − Yanlış ÷ 4', () {
      expect(netHesapla(20, 12), 17.0);
      expect(netHesapla(18, 3), 17.25);
      expect(netHesapla(0, 4), -1.0);
    });
    test('Gösterim 2 ondalık ve virgül', () {
      expect(netYaz(netHesapla(18, 3)), '17,25 net');
      expect(netYaz(17), '17,00 net');
    });
  });

  group('Biçim', () {
    test('Türkçe tarih', () {
      expect(tarihYaz('2026-12-19'), '19 Aralık 2026');
      expect(tarihYaz('2027-06-19', gunAdi: true), '19 Haziran 2027 Cumartesi');
    });
    test('Süre', () {
      expect(sureYaz(130), '2s 10dk');
      expect(sureYaz(180), '3s');
      expect(sureYaz(45), '45dk');
    });
    test('İstanbul gün sınırı gece 00:00', () {
      // 20:59 UTC = 23:59 İstanbul, 21:00 UTC = 00:00 İstanbul
      expect(gunAnahtari(DateTime.utc(2026, 12, 19, 20, 59)), '2026-12-19');
      expect(gunAnahtari(DateTime.utc(2026, 12, 19, 21, 0)), '2026-12-20');
    });
  });

  group('YKS sayacı', () {
    test('2027 sınavına sayar', () {
      final d = yksDurumu('2026-12-19');
      expect(d.yil, 2027);
      expect(d.kalanGun, 182);
      expect(d.kalanHafta, 26);
    });
    test('TYT günü 0, AYT günü hâlâ 2027', () {
      expect(yksDurumu('2027-06-19').kalanGun, 0);
      expect(yksDurumu('2027-06-20').yil, 2027);
      expect(yksDurumu('2027-06-20').kalanGun, 0);
    });
    test('AYT gününün ertesi günü 2028 (tahmini) sayılır', () {
      final d = yksDurumu('2027-06-21');
      expect(d.yil, 2028);
      expect(d.tarihBelli, isTrue);
      expect(d.tahmini, isTrue);
      expect(d.kalanGun, gunFarki('2027-06-21', '2028-06-17'));
    });
    test('Listede sonraki yıl yoksa Tarih bekleniyor', () {
      const liste = [YksSinavi(2027, '2027-06-19', '2027-06-20')];
      final d = yksDurumu('2027-06-21', liste: liste);
      expect(d.yil, 2028);
      expect(d.tarihBelli, isFalse);
      expect(d.tahmini, isFalse);
    });
    test('2027 resmî tarih tahmini değil', () {
      expect(yksDurumu('2026-12-19').tahmini, isFalse);
    });
    test('2028 listeye eklenince ona sayar', () {
      const liste = [
        YksSinavi(2027, '2027-06-19', '2027-06-20'),
        YksSinavi(2028, '2028-06-17', '2028-06-18'),
      ];
      final d = yksDurumu('2027-06-21', liste: liste);
      expect(d.yil, 2028);
      expect(d.kalanGun, gunFarki('2027-06-21', '2028-06-17'));
    });
  });

  group('Çalışma serisi', () {
    test('Ardışık tamam günler seriyi artırır', () {
      final s = serileriHesapla(
        bugun: '2026-12-10',
        calismaBaslangici: '2026-12-07',
        calismaTamamGunler: {'2026-12-07', '2026-12-08', '2026-12-09'},
        uykuBaslangici: null,
        uykuTamamGunler: {},
      );
      expect(s.calisma, 3);
      expect(s.kalanHak, 3);
    });
    test('Bugün henüz tutturulmadıysa seri bozulmaz, tutturulunca +1', () {
      final s = serileriHesapla(
        bugun: '2026-12-10',
        calismaBaslangici: '2026-12-09',
        calismaTamamGunler: {'2026-12-09', '2026-12-10'},
        uykuBaslangici: null,
        uykuTamamGunler: {},
      );
      expect(s.calisma, 2);
      expect(s.bugunCalismaTamam, isTrue);
    });
    test('Kaçırılan günde dondurma hakkı kullanılır', () {
      final s = serileriHesapla(
        bugun: '2026-12-10',
        calismaBaslangici: '2026-12-06',
        calismaTamamGunler: {'2026-12-06', '2026-12-07', '2026-12-09'},
        uykuBaslangici: null,
        uykuTamamGunler: {},
      );
      expect(s.calisma, 3);
      expect(s.kalanHak, 2);
      expect(s.dondurulanGunler, {'2026-12-08'});
    });
    test('Haklar bitince seri sıfırlanır', () {
      final s = serileriHesapla(
        bugun: '2026-12-10',
        calismaBaslangici: '2026-12-01',
        calismaTamamGunler: {'2026-12-01', '2026-12-09'},
        uykuBaslangici: null,
        uykuTamamGunler: {},
      );
      // 2,3,4 dondurulur; 5'te hak yok -> 0; 9'da 1
      expect(s.calisma, 1);
      expect(s.kalanHak, 0);
    });
    test('Her ayın 1\'inde haklar yenilenir', () {
      final s = serileriHesapla(
        bugun: '2027-01-03',
        calismaBaslangici: '2026-12-25',
        calismaTamamGunler: {
          '2026-12-25',
          '2026-12-26',
          '2026-12-30',
          '2027-01-02',
        },
        uykuBaslangici: null,
        uykuTamamGunler: {},
      );
      // Aralık: 27,28,29 dondurulur (3 hak), 31'de hak yok -> sıfır
      // Ocak: 1'de seri 0 olduğu için hak harcanmaz, 2'de seri 1
      expect(s.calisma, 1);
      expect(s.kalanHak, 3);
    });
    test('Seri 0 iken hak harcanmaz', () {
      final s = serileriHesapla(
        bugun: '2026-12-10',
        calismaBaslangici: '2026-12-05',
        calismaTamamGunler: {},
        uykuBaslangici: null,
        uykuTamamGunler: {},
      );
      expect(s.calisma, 0);
      expect(s.kalanHak, 3);
    });
  });

  group('Uyku serisi', () {
    test('Hedef ± tolerans içinde', () {
      // İstanbul 23:50 yatış (20:50 UTC), 06:45 kalkış (03:45 UTC)
      expect(
        uykuHedefte(
          yatis: DateTime.utc(2026, 12, 9, 20, 50),
          kalkis: DateTime.utc(2026, 12, 10, 3, 45),
          hedefYatisDk: 23 * 60 + 30,
          hedefKalkisDk: 6 * 60 + 30,
          toleransDk: 30,
        ),
        isTrue,
      );
    });
    test('Gece yarısını aşan fark doğru hesaplanır', () {
      expect(dakikaFarki(10, 23 * 60 + 50), 20);
      // 00:20 yatış, hedef 23:30 -> 50 dk -> hedef dışı
      expect(
        uykuHedefte(
          yatis: DateTime.utc(2026, 12, 9, 21, 20),
          kalkis: DateTime.utc(2026, 12, 10, 3, 30),
          hedefYatisDk: 23 * 60 + 30,
          hedefKalkisDk: 6 * 60 + 30,
          toleransDk: 30,
        ),
        isFalse,
      );
    });
    test('Uyku serisi dondurma haklarını çalışma serisiyle paylaşır', () {
      final s = serileriHesapla(
        bugun: '2026-12-10',
        calismaBaslangici: '2026-12-07',
        calismaTamamGunler: {'2026-12-07', '2026-12-09'},
        uykuBaslangici: '2026-12-07',
        uykuTamamGunler: {'2026-12-07', '2026-12-09', '2026-12-10'},
      );
      // 8 Aralık: çalışma da uyku da kaçırıldı -> 2 hak gider
      expect(s.calisma, 2);
      expect(s.uyku, 3);
      expect(s.kalanHak, 1);
    });
  });

  group('Otomatik aktarma', () {
    test('Yapılmamış eski görevler bugüne taşınır, ilk tarih saklanır', () {
      final a = aktarilacaklar(const [
        AktarmaGirdisi(id: 'a', tarih: '2026-12-18', yapildi: false),
        AktarmaGirdisi(id: 'b', tarih: '2026-12-18', yapildi: true),
        AktarmaGirdisi(id: 'c', tarih: '2026-12-19', yapildi: false),
        AktarmaGirdisi(
          id: 'd',
          tarih: '2026-12-17',
          yapildi: false,
          ilkTarih: '2026-12-15',
        ),
      ], '2026-12-19');
      expect(a.map((e) => e.id), ['a', 'd']);
      expect(a[0].yeniTarih, '2026-12-19');
      expect(a[0].ilkTarih, '2026-12-18');
      expect(a[1].ilkTarih, '2026-12-15');
    });
    test('Telefon günlerce kapalı kaldıysa da bugüne gelir', () {
      final a = aktarilacaklar(const [
        AktarmaGirdisi(id: 'a', tarih: '2026-12-10', yapildi: false),
      ], '2026-12-19');
      expect(a.single.yeniTarih, '2026-12-19');
    });
    test('Etiket', () {
      expect(aktarmaEtiketi('2026-12-19', '2026-12-18'), 'dünden aktarıldı');
      expect(
        aktarmaEtiketi('2026-12-19', '2026-12-16'),
        '3 gün önceden aktarıldı',
      );
      expect(aktarmaEtiketi('2026-12-19', null), isNull);
    });
  });

  group('Aralıklı tekrar', () {
    test('1 → 7 → 30 gün, sonra tamam', () {
      final ilk = ilkTekrar('2026-12-01');
      expect(ilk.asama, 0);
      expect(ilk.tarih, '2026-12-02');
      final b = tekrarSonucu(0, true, '2026-12-02');
      expect(b.asama, 1);
      expect(b.tarih, '2026-12-09');
      final c = tekrarSonucu(1, true, '2026-12-09');
      expect(c.asama, 2);
      expect(c.tarih, '2027-01-08');
      final d = tekrarSonucu(2, true, '2027-01-08');
      expect(d.tamamlandi, isTrue);
      expect(d.tarih, isNull);
    });
    test('Yanlışsa 1 güne döner', () {
      final s = tekrarSonucu(2, false, '2027-01-08');
      expect(s.asama, 0);
      expect(s.tarih, '2027-01-09');
    });
    test('Tekrar zamanı', () {
      expect(tekrarZamaniGeldi(0, '2026-12-02', '2026-12-02'), isTrue);
      expect(tekrarZamaniGeldi(0, '2026-12-03', '2026-12-02'), isFalse);
      expect(tekrarZamaniGeldi(3, null, '2026-12-02'), isFalse);
    });
  });

  group('Odak hesabı ve odaktan çıkış', () {
    final t0 = DateTime.utc(2026, 12, 19, 10);
    OdakHesap yeni() => OdakHesap(baslangic: t0, planSn: 25 * 60);

    test('Zaman damgasıyla ölçülür', () {
      final h = yeni();
      expect(h.olculenSn(t0.add(const Duration(minutes: 10))), 600);
      expect(h.bittiMi(t0.add(const Duration(minutes: 25))), isTrue);
      expect(h.olculenSn(t0.add(const Duration(hours: 2))), 1500);
    });

    test('Başka uygulamaya geçmek 1 çıkış; süre sayılmaz, bitiş kayar', () {
      var h = yeni();
      h = h.arkaPlanaGecti(t0.add(const Duration(minutes: 5)));
      h = h.onPlanaDondu(t0.add(const Duration(minutes: 8)), kilitti: false);
      expect(h.cikisSayisi, 1);
      expect(h.olculenSn(t0.add(const Duration(minutes: 10))), 7 * 60);
      expect(h.bitis(), t0.add(const Duration(minutes: 28)));
    });

    test('Ekranı kilitlemek çıkış sayılmaz, süre sayar', () {
      var h = yeni();
      h = h.arkaPlanaGecti(t0.add(const Duration(minutes: 5)));
      h = h.onPlanaDondu(t0.add(const Duration(minutes: 15)), kilitti: true);
      expect(h.cikisSayisi, 0);
      expect(h.olculenSn(t0.add(const Duration(minutes: 15))), 15 * 60);
      expect(h.bitis(), t0.add(const Duration(minutes: 25)));
    });

    test('Web: sayfa görünmezken süre sayılmaz ama çıkış yazılmaz', () {
      var h = yeni();
      h = h.arkaPlanaGecti(t0.add(const Duration(minutes: 5)));
      h = h.onPlanaDondu(
        t0.add(const Duration(minutes: 9)),
        kilitti: false,
        cikisSayilir: false,
      );
      expect(h.cikisSayisi, 0);
      expect(h.olculenSn(t0.add(const Duration(minutes: 9))), 5 * 60);
    });

    test('Kilit algılama: zamanlar yakınsa kilit', () {
      final a = t0.add(const Duration(minutes: 5));
      expect(kilitMi(a, a.add(const Duration(milliseconds: 600))), isTrue);
      expect(kilitMi(a, a.subtract(const Duration(seconds: 1))), isTrue);
      expect(kilitMi(a, a.add(const Duration(minutes: 2))), isFalse);
      expect(kilitMi(a, null), isFalse);
    });

    test('Duraklatma süreyi durdurur, çıkış saymaz', () {
      var h = yeni();
      h = h.duraklat(t0.add(const Duration(minutes: 5)));
      expect(h.olculenSn(t0.add(const Duration(minutes: 9))), 300);
      h = h.devamEt(t0.add(const Duration(minutes: 10)));
      expect(h.olculenSn(t0.add(const Duration(minutes: 12))), 7 * 60);
      expect(h.cikisSayisi, 0);
    });

    test('JSON ile saklanıp geri yüklenir', () {
      var h = yeni().arkaPlanaGecti(t0.add(const Duration(minutes: 1)));
      final g = OdakHesap.fromJson(h.toJson());
      expect(g.disaridanBeri, h.disaridanBeri);
      expect(g.planSn, h.planSn);
    });
  });
}
