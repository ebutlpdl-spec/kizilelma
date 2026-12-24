-- schema.sql güvenlik ve iş kuralı testleri. Her kontrol başarısızsa hata verir.
\set ON_ERROR_STOP 1
set client_min_messages = warning;

create function pg_temp.giris(k uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', coalesce(k::text, ''), false);
end $$;
create function pg_temp.esit(gercek anyelement, beklenen anyelement, ad text) returns void language plpgsql as $$
begin
  if gercek is distinct from beklenen then
    raise exception 'BAŞARISIZ: % (beklenen %, gelen %)', ad, beklenen, gercek;
  end if;
  raise notice 'tamam: %', ad;
end $$;
grant execute on all functions in schema pg_temp to authenticated, anon;
set client_min_messages = notice;

-- Kullanıcılar: A, B ve odaya üye olmayan C
insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-00000000000a', 'a@ornek.test', '{"ad":"Elif"}'),
  ('00000000-0000-0000-0000-00000000000b', 'b@ornek.test', '{"ad":"Mert"}'),
  ('00000000-0000-0000-0000-00000000000c', 'c@ornek.test', '{}');

select pg_temp.esit((select count(*) from public.profiller), 3::bigint, 'kayıtta profil oluşur');
select pg_temp.esit((select count(*) from public.ayarlar), 3::bigint, 'kayıtta ayarlar oluşur');
select pg_temp.esit((select count(*) from public.durum), 3::bigint, 'kayıtta durum oluşur');
select pg_temp.esit((select ad from public.profiller where id = '00000000-0000-0000-0000-00000000000c'), 'Öğrenci', 'ad yoksa "Öğrenci"');

-- ---- A kendi soru kaydını yazar ----
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
insert into public.kayitlar (tablo, id, veri) values
  ('soru_kayitlari', 's1', '{"ders":"Matematik","dogru":17,"yanlis":3}'),
  ('defter_kayitlari', 'd1', '{"notMetni":"gizli not"}');
select pg_temp.esit((select count(*) from public.kayitlar), 2::bigint, 'A kendi kayıtlarını görür');
-- Defter klasörleri (yeni tablo adı) yazılabilir; geçersiz ad yazılamaz.
insert into public.kayitlar (tablo, id, veri) values ('klasorler', 'k1', '{"ad":"Türev"}');
select pg_temp.esit((select count(*) from public.kayitlar where tablo = 'klasorler'), 1::bigint, 'klasörler sunucuya yazılabilir');
delete from public.kayitlar where tablo = 'klasorler';
do $$
begin
  insert into public.kayitlar (tablo, id) values ('Kötü Ad!', 'x');
  raise exception 'BAŞARISIZ: geçersiz tablo adı yazılabildi';
exception when check_violation then raise notice 'tamam: geçersiz tablo adı yazılamaz';
end $$;
select pg_temp.esit((select sunucu_zamani is not null from public.kayitlar where id = 's1'), true, 'sunucu zamanı yazılır');
update public.kayitlar set veri = '{"ders":"yeni"}', guncellendi = now() + interval '1 hour' where id = 's1';
update public.kayitlar set veri = '{"ders":"eski"}', guncellendi = now() - interval '1 hour' where id = 's1';
select pg_temp.esit((select veri ->> 'ders' from public.kayitlar where id = 's1'), 'yeni', 'eski düzenleme yenisinin üzerine yazamaz');

-- ---- B, A'nın soru kayıtlarını göremez / değiştiremez ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select pg_temp.esit((select count(*) from public.kayitlar), 0::bigint, 'B, A''nın soru kayıtlarını göremez');
select pg_temp.esit((select count(*) from public.kayitlar where tablo = 'soru_kayitlari'), 0::bigint, 'B soru_kayitlari sorgusunda boş görür');
with g as (update public.kayitlar set veri = '{}' where id = 's1' returning 1)
  select pg_temp.esit((select count(*) from g), 0::bigint, 'B, A''nın kaydını güncelleyemez');
with g as (delete from public.kayitlar where id = 's1' returning 1)
  select pg_temp.esit((select count(*) from g), 0::bigint, 'B, A''nın kaydını silemez');
do $$
begin
  insert into public.kayitlar (user_id, tablo, id) values ('00000000-0000-0000-0000-00000000000a', 'soru_kayitlari', 'sahte');
  raise exception 'BAŞARISIZ: B, A adına kayıt ekleyebildi';
exception when insufficient_privilege then raise notice 'tamam: B, A adına kayıt ekleyemez';
end $$;
select pg_temp.esit((select count(*) from public.profiller), 1::bigint, 'B sadece kendi profilini görür');
select pg_temp.esit((select count(*) from public.ayarlar), 1::bigint, 'B sadece kendi ayarlarını görür');
select pg_temp.esit((select count(*) from public.durum), 1::bigint, 'B sadece kendi durumunu görür');

-- ---- Giriş yapmamış kişi hiçbir şey göremez ----
reset role;
set role anon;
select pg_temp.giris(null);
do $$
begin
  perform count(*) from public.kayitlar;
  raise exception 'BAŞARISIZ: anon kayıtları okuyabildi';
exception when insufficient_privilege then raise notice 'tamam: giriş yapmamış kişi tabloları okuyamaz';
end $$;
do $$
begin
  perform public.oda_tablosu(gen_random_uuid());
  raise exception 'BAŞARISIZ: anon oda tablosunu çağırabildi';
exception when insufficient_privilege then raise notice 'tamam: giriş yapmamış kişi oda fonksiyonlarını çağıramaz';
end $$;
reset role;
set role authenticated;

-- ---- Odak seansları: ölçülen ve elle ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
insert into public.odak_seanslari (id, baslangic, bitis, olculen_sn, elle, ders, gun) values
  ('o1', now() - interval '60 minutes', now() - interval '5 minutes', 50 * 60, false, 'Fizik', public.istanbul_bugun()),
  ('o2', now() - interval '2 hours', now() - interval '2 hours', 30 * 60, true, null, public.istanbul_bugun()),
  ('o3', now() - interval '3 days', now() - interval '3 days' + interval '40 minutes', 40 * 60, false, 'Kimya', public.istanbul_bugun() - 1);
do $$
begin
  insert into public.odak_seanslari (id, baslangic, bitis, olculen_sn, gun)
    values ('hile', now() - interval '10 minutes', now(), 5 * 3600, public.istanbul_bugun());
  raise exception 'BAŞARISIZ: süreden uzun ölçülen seans kabul edildi';
exception when check_violation then raise notice 'tamam: ölçülen süre seans süresini geçemez';
end $$;
update public.durum set calisma_serisi = 12, uyku_serisi = 4, son_deneme_net = 71.25,
  su_an_ders = 'Fizik', seans_baslangic = now() - interval '18 minutes', seans_bitis = now() + interval '32 minutes',
  cikis_sayisi_bugun = 2, cikis_gunu = public.istanbul_bugun();
update public.ayarlar set gunluk_minimum_dk = 45, guncellendi = now();
update public.ayarlar set gunluk_minimum_dk = 300, guncellendi = now() - interval '1 day';
select pg_temp.esit((select gunluk_minimum_dk from public.ayarlar), 45, 'eski ayar yenisinin üzerine yazamaz');

-- ---- Oda kurma ve katılma ----
create temp table oda as select * from public.oda_kur('Sayısalcılar');
select pg_temp.esit((select davet_kodu ~ '^[A-Z0-9]{6}$' from oda), true, 'davet kodu 6 karakter');
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select pg_temp.esit(public.odaya_katil(lower((select davet_kodu from oda))), (select id from oda), 'B küçük harfle yazılmış kodla katılır');
select pg_temp.esit(public.odaya_katil((select davet_kodu from oda)), (select id from oda), 'ikinci kez katılmak sorun değil');
select pg_temp.esit((select uye_sayisi from public.odalarim()), 2, 'odada 2 üye');
do $$
begin
  perform public.odaya_katil('ZZZZZZ');
  raise exception 'BAŞARISIZ: olmayan kod kabul edildi';
exception when sqlstate 'P0002' then raise notice 'tamam: yanlış kod reddedilir';
end $$;
do $$
begin
  insert into public.oda_uyeleri (oda_id, user_id) values ((select id from oda), '00000000-0000-0000-0000-00000000000c');
  raise exception 'BAŞARISIZ: üyelik doğrudan eklenebildi';
exception when insufficient_privilege then raise notice 'tamam: odaya fonksiyon dışında üye eklenemez';
end $$;

-- ---- Oda tablosu: B, A'yı görür ----
create temp table t1 as select * from public.oda_tablosu((select id from oda));
select pg_temp.esit((select count(*) from t1), 2::bigint, 'oda tablosunda 2 kişi');
select pg_temp.esit((select ad from t1 limit 1), 'Elif', 'sıralamada en çok çalışan üstte');
select pg_temp.esit((select bugun_dk from t1 where ad = 'Elif'), 80, 'bugün: ölçülen 50 dk + elle eklenen 30 dk');
select pg_temp.esit((select hafta_dk from t1 where ad = 'Elif'),
  case when date_trunc('week', public.istanbul_bugun()) <= public.istanbul_bugun() - 1 then 120 else 80 end,
  'hafta: bu haftanın toplam süresi (elle eklenen dahil)');
select pg_temp.esit((select hedefe_ulasti from t1 where ad = 'Elif'), true, 'günlük hedefe ulaştı');
select pg_temp.esit((select calisma_serisi from t1 where ad = 'Elif'), 12, 'çalışma serisi görünür');
select pg_temp.esit((select calisiyor_ders from t1 where ad = 'Elif'), 'Fizik', '"Fizik çalışıyor" görünür');
select pg_temp.esit((select calisiyor_dk from t1 where ad = 'Elif'), 18, '"· 18 dk" görünür');
select pg_temp.esit((select cikis_sayisi from t1 where ad = 'Elif'), 2, 'çıkış sayısı varsayılan olarak görünür');
select pg_temp.esit((select son_deneme_net from t1 where ad = 'Elif'), null::numeric, 'deneme neti varsayılan olarak gizli');
select pg_temp.esit((select ben from t1 where ad = 'Mert'), true, 'kendi satırım işaretli');
-- Oda tablosu soru, doğru/yanlış, not ya da uyku saati döndürmez
select pg_temp.esit((
  select count(*) from unnest((select proargnames from pg_proc where proname = 'oda_tablosu')) a
  where a ~ '(dogru|yanlis|bos|soru|not|defter|konu|uyku_saat|yatis|kalkis|email|gorev)'), 0::bigint,
  'oda tablosu soru, doğru/yanlış, not, konu, uyku saati, e-posta döndürmez');

-- ---- Gizlilik ayarları ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
update public.ayarlar set oda_su_an_calisiyor = false, oda_cikis_sayisi = false, oda_deneme_neti = true, guncellendi = now();
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
create temp table t2 as select * from public.oda_tablosu((select id from oda));
select pg_temp.esit((select calisiyor_ders from t2 where ad = 'Elif'), null::text, '"şu an çalışıyor" kapatılınca gizlenir');
select pg_temp.esit((select cikis_sayisi from t2 where ad = 'Elif'), null::int, 'çıkış sayısı kapatılınca gizlenir');
select pg_temp.esit((select son_deneme_net from t2 where ad = 'Elif'), 71.25::numeric, 'deneme neti açılınca görünür');
select pg_temp.esit((select bugun_dk from t2 where ad = 'Elif'), 80, 'süre her zaman görünür');

-- ---- Günlük hedef: o günün hedefi en az hedefin yerine geçer ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
insert into public.kayitlar (tablo, id, veri) values ('gunluk_hedefler', public.istanbul_bugun()::text,
  jsonb_build_object('id', public.istanbul_bugun()::text, 'gun', public.istanbul_bugun()::text, 'hedefDk', 120));
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select pg_temp.esit((select hedefe_ulasti from public.oda_tablosu((select id from oda)) where ad = 'Elif'), false,
  'bugünkü hedef (120 dk) en az hedefin (45 dk) yerine geçer: 80 dk yetmez');
do $$
begin
  perform public.gunun_hedefi('00000000-0000-0000-0000-00000000000a', public.istanbul_bugun());
  raise exception 'BAŞARISIZ: başkasının hedefi doğrudan okundu';
exception when insufficient_privilege then raise notice 'tamam: başkasının hedefi doğrudan okunamaz';
end $$;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
update public.kayitlar set veri = jsonb_set(veri, '{hedefDk}', '60'), guncellendi = now() + interval '1 second'
  where tablo = 'gunluk_hedefler';
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select pg_temp.esit((select hedefe_ulasti from public.oda_tablosu((select id from oda)) where ad = 'Elif'), true,
  'hedef 60 dk''ya inince 80 dk ile ulaşıldı');

-- ---- Odaya üye olmayan C, oda tablosunu okuyamaz ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000c');
do $$
begin
  perform * from public.oda_tablosu((select id from oda));
  raise exception 'BAŞARISIZ: üye olmayan oda tablosunu okudu';
exception when insufficient_privilege then raise notice 'tamam: üye olmayan oda tablosunu okuyamaz';
end $$;
select pg_temp.esit((select count(*) from public.odalar), 0::bigint, 'üye olmayan odayı göremez');
select pg_temp.esit((select count(*) from public.oda_uyeleri), 0::bigint, 'üye olmayan üyelikleri göremez');
select pg_temp.esit((select count(*) from public.odak_seanslari), 0::bigint, 'C, A''nın seanslarını göremez');

-- ---- Birlikte seans ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
create temp table os as select public.ortak_seans_baslat((select id from oda), 50, 'Matematik') as id;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select pg_temp.esit((select baslatan_ad || ' · ' || sure_dk from public.ortak_seanslar where id = (select id from os)), 'Mert · 50', 'A birlikte seansı görür');
select pg_temp.giris('00000000-0000-0000-0000-00000000000c');
select pg_temp.esit((select count(*) from public.ortak_seanslar), 0::bigint, 'C birlikte seansı göremez');
do $$
begin
  perform public.ortak_seans_baslat((select id from oda), 25, null);
  raise exception 'BAŞARISIZ: üye olmayan seans başlattı';
exception when insufficient_privilege then raise notice 'tamam: üye olmayan birlikte seans başlatamaz';
end $$;
select pg_temp.esit((select count(*) from pg_publication_tables where tablename = 'ortak_seanslar'), 1::bigint, 'birlikte seans canlı yayında');

-- ---- 20 kişi sınırı ----
reset role;
insert into auth.users (id) select ('00000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid from generate_series(100, 118) i;
set role authenticated;
do $$
declare k text := (select davet_kodu from oda);
begin
  for i in 100..117 loop
    perform pg_temp.giris(('00000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid);
    perform public.odaya_katil(k);
  end loop;
end $$;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select pg_temp.esit((select uye_sayisi from public.odalarim()), 20, 'oda 20 kişi');
select pg_temp.giris('00000000-0000-0000-0000-000000000118');
do $$
begin
  perform public.odaya_katil((select davet_kodu from oda));
  raise exception 'BAŞARISIZ: 21. kişi katıldı';
exception when sqlstate 'P0001' then raise notice 'tamam: 21. kişi katılamaz (oda dolu)';
end $$;

-- ---- Fotoğraf alanı: herkes sadece kendi klasörü ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
insert into storage.objects (bucket_id, name) values ('fotograflar', '00000000-0000-0000-0000-00000000000a/d1.jpg');
select pg_temp.esit((select count(*) from storage.objects), 1::bigint, 'A kendi fotoğrafını görür');
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select pg_temp.esit((select count(*) from storage.objects), 0::bigint, 'B, A''nın fotoğrafını göremez');
do $$
begin
  insert into storage.objects (bucket_id, name) values ('fotograflar', '00000000-0000-0000-0000-00000000000a/sahte.jpg');
  raise exception 'BAŞARISIZ: B, A''nın klasörüne yükledi';
exception when insufficient_privilege then raise notice 'tamam: B, A''nın klasörüne yükleyemez';
end $$;
reset role;
select pg_temp.esit((select public from storage.buckets where id = 'fotograflar'), false, 'fotoğraf alanı herkese açık değil');
set role authenticated;

-- ---- iPhone widget'ı: widget kodu ve özet ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
update public.durum set kalan_hak = 2;
insert into public.kayitlar (tablo, id, veri) values
  ('gorevler', 'g1', jsonb_build_object('baslik','Fizik: Hareket testi','ders','Fizik','tarih',public.istanbul_bugun()::text,'saatDk',1140,'sureDk',45,'yapildi',true)),
  ('gorevler', 'g2', jsonb_build_object('baslik','Matematik: Türev','ders','Matematik','tarih',public.istanbul_bugun()::text,'ilkTarih',(public.istanbul_bugun()-1)::text,'yapildi',false)),
  ('gorevler', 'g3', jsonb_build_object('baslik','Dünün işi','ders','Kimya','tarih',(public.istanbul_bugun()-1)::text,'yapildi',false)),
  ('gorevler', 'g4', jsonb_build_object('baslik','Takvim etkinliği','tarih',public.istanbul_bugun()::text,'etkinlik',true));
insert into public.kayitlar (tablo, id, veri, silindi) values
  ('gorevler', 'g5', jsonb_build_object('baslik','Silinen görev','tarih',public.istanbul_bugun()::text), true);
create temp table wk (kod text);
grant all on wk to authenticated, anon;
insert into wk select public.widget_kodu_yenile();
select pg_temp.esit((select char_length(kod) from wk), 64, 'widget kodu 64 karakter');
do $$
begin
  perform count(*) from public.widget_kodlari;
  raise exception 'BAŞARISIZ: kullanıcı widget_kodlari tablosunu okudu';
exception when insufficient_privilege then raise notice 'tamam: widget_kodlari tablosuna doğrudan erişim yok';
end $$;

-- Kodla (giriş yapmadan) özet alınır
reset role;
set role anon;
select pg_temp.giris(null);
select pg_temp.esit((select (public.widget_ozeti((select kod from wk)) ->> 'bugun_olculen_dk')::numeric), 80::numeric, 'özet: ölçülen ve elle eklenen süre birlikte (50 + 30)');
select pg_temp.esit((select (public.widget_ozeti((select kod from wk)) ->> 'hedef_dk')::int), 60, 'özet: bugünün yazılan hedefi (en az hedef 45 dk değil)');
select pg_temp.esit((select (public.widget_ozeti((select kod from wk)) ->> 'seri')::int), 12, 'özet: çalışma serisi');
select pg_temp.esit((select (public.widget_ozeti((select kod from wk)) ->> 'kalan_hak')::int), 2, 'özet: kalan dondurma hakkı');
select pg_temp.esit((select jsonb_array_length(public.widget_ozeti((select kod from wk)) -> 'gorevler')), 2, 'özet: sadece bugünün görevleri (dünkü, etkinlik ve silinen yok)');
select pg_temp.esit((select (public.widget_ozeti((select kod from wk)) -> 'gorevler' -> 0 ->> 'yapildi')::boolean), true, 'özet: görev durumu');
select pg_temp.esit((select (public.widget_ozeti((select kod from wk)) -> 'gorevler' -> 1 ->> 'aktarildi')::boolean), true, 'özet: dünden aktarılan görev işaretli');
-- Özet sadece izin verilen alanları içerir
select pg_temp.esit((select array_agg(k order by k) from jsonb_object_keys(public.widget_ozeti((select kod from wk))) k),
  array['bugun_olculen_dk','gorevler','gun','hedef_dk','kalan_hak','seri'], 'özet: sadece izinli alanlar (soru sayısı, not, uyku yok)');
do $$
begin
  perform public.widget_ozeti('yanlis-kod');
  raise exception 'BAŞARISIZ: yanlış kod kabul edildi';
exception when sqlstate '28000' then raise notice 'tamam: yanlış widget kodu reddedilir';
end $$;
do $$
begin
  perform public.widget_ozeti(null);
  raise exception 'BAŞARISIZ: boş kod kabul edildi';
exception when sqlstate '28000' then raise notice 'tamam: boş widget kodu reddedilir';
end $$;
do $$
begin
  perform public.widget_kodu_yenile();
  raise exception 'BAŞARISIZ: anon kod üretti';
exception when insufficient_privilege then raise notice 'tamam: anon widget kodu üretemez';
end $$;
reset role;
set role authenticated;

-- B'nin kodu A'nın verisini göstermez; kod yenilenince eskisi iptal olur
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
create temp table wk_b (kod text);
grant all on wk_b to authenticated, anon;
insert into wk_b select public.widget_kodu_yenile();
select pg_temp.esit((select jsonb_array_length(public.widget_ozeti((select kod from wk_b)) -> 'gorevler')), 0, 'B''nin özetinde A''nın görevleri yok');
select pg_temp.esit((select (public.widget_ozeti((select kod from wk_b)) ->> 'seri')::int), 0, 'B''nin özetinde A''nın serisi yok');
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
create temp table wk_yeni (kod text);
grant all on wk_yeni to authenticated, anon;
insert into wk_yeni select public.widget_kodu_yenile();
do $$
begin
  perform public.widget_ozeti((select kod from wk));
  raise exception 'BAŞARISIZ: eski kod hâlâ çalışıyor';
exception when sqlstate '28000' then raise notice 'tamam: kod yenilenince eskisi iptal olur';
end $$;
select pg_temp.esit((select (public.widget_ozeti((select kod from wk_yeni)) ->> 'seri')::int), 12, 'yeni kod çalışır');
select public.widget_kodu_iptal();
do $$
begin
  perform public.widget_ozeti((select kod from wk_yeni));
  raise exception 'BAŞARISIZ: iptal edilen kod çalışıyor';
exception when sqlstate '28000' then raise notice 'tamam: iptal edilen kod çalışmaz';
end $$;

-- ---- iPhone widget'ları: takvim ve uyku ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
create temp table wk2 (kod text);
grant all on wk2 to authenticated, anon;
insert into wk2 select public.widget_kodu_yenile();
update public.durum set uyku_serisi = 4;
update public.ayarlar set veri = jsonb_build_object('uyku_yatis_dk','1410','uyku_kalkis_dk','390','uyku_tolerans_dk','30'), guncellendi = now() + interval '1 hour';
insert into public.kayitlar (tablo, id, veri) values
  ('gorevler', 'g6', jsonb_build_object('baslik','Yarının işi','ders','Biyoloji','tarih',(public.istanbul_bugun()+1)::text,'saatDk',600,'yapildi',false)),
  ('uyku_kayitlari', 'u1', jsonb_build_object('gece','2026-12-19','yatis',(extract(epoch from timestamptz '2026-12-18 23:20+03')*1000)::bigint,'kalkis',(extract(epoch from timestamptz '2026-12-19 06:40+03')*1000)::bigint)),
  ('uyku_kayitlari', 'u2', jsonb_build_object('gece','2026-12-18','yatis',(extract(epoch from timestamptz '2026-12-18 01:10+03')*1000)::bigint,'kalkis',(extract(epoch from timestamptz '2026-12-18 09:00+03')*1000)::bigint)),
  ('uyku_kayitlari', 'u3', jsonb_build_object('gece','2026-12-17','yatis','2026-12-16T20:30:00Z','kalkis','2026-12-17T03:30:00Z')),
  ('uyku_kayitlari', 'u4', jsonb_build_object('gece','2026-12-20','yatis',(extract(epoch from timestamptz '2026-12-19 23:50+03')*1000)::bigint));
reset role;
set role anon;
select pg_temp.giris(null);
-- Takvim
select pg_temp.esit((select jsonb_array_length(public.widget_takvim((select kod from wk2)) -> 'hafta')), 7, 'takvim: hafta 7 gün');
select pg_temp.esit((select (e ->> 'toplam')::int from jsonb_array_elements(public.widget_takvim((select kod from wk2)) -> 'hafta') e where e ->> 'tarih' = public.istanbul_bugun()::text), 2, 'takvim: bugünün görev sayısı (etkinlik ve silinen hariç)');
select pg_temp.esit((select (e ->> 'yapilan')::int from jsonb_array_elements(public.widget_takvim((select kod from wk2)) -> 'hafta') e where e ->> 'tarih' = public.istanbul_bugun()::text), 1, 'takvim: bugün yapılan');
select pg_temp.esit((select jsonb_array_length(public.widget_takvim((select kod from wk2)) -> 'gorevler')), 3, 'takvim: bugün ve yarının görevleri');
select pg_temp.esit((select array_agg(k order by k) from jsonb_object_keys(public.widget_takvim((select kod from wk2))) k), array['gorevler','gun','hafta'], 'takvim: sadece izinli alanlar');
-- Uyku
select pg_temp.esit((select (public.widget_uyku((select kod from wk2)) ->> 'seri')::int), 4, 'uyku: seri');
select pg_temp.esit((select (public.widget_uyku((select kod from wk2)) ->> 'hedef_yatis_dk')::int), 1410, 'uyku: hedef yatış');
select pg_temp.esit((select jsonb_array_length(public.widget_uyku((select kod from wk2)) -> 'geceler')), 3, 'uyku: kalkışı olmayan gece listede yok');
select pg_temp.esit((select (public.widget_uyku((select kod from wk2)) -> 'geceler' -> 2 ->> 'yatis_dk')::int), 1400, 'uyku: yatış 23:20 (İstanbul saati)');
select pg_temp.esit((select (public.widget_uyku((select kod from wk2)) -> 'geceler' -> 2 ->> 'hedefte')::boolean), true, 'uyku: hedef içindeki gece');
select pg_temp.esit((select (public.widget_uyku((select kod from wk2)) -> 'geceler' -> 1 ->> 'hedefte')::boolean), false, 'uyku: hedef dışındaki gece');
select pg_temp.esit((select (public.widget_uyku((select kod from wk2)) -> 'geceler' -> 0 ->> 'yatis_dk')::int), 1410, 'uyku: metin biçimli zaman damgası da okunur (23:30)');
do $$ begin perform public.widget_takvim('yanlis'); raise exception 'BAŞARISIZ: yanlış kodla takvim'; exception when sqlstate '28000' then raise notice 'tamam: takvim yanlış kodu reddeder'; end $$;
do $$ begin perform public.widget_uyku(null); raise exception 'BAŞARISIZ: boş kodla uyku'; exception when sqlstate '28000' then raise notice 'tamam: uyku boş kodu reddeder'; end $$;
do $$ begin perform public.widget_kullanici('x'); raise exception 'BAŞARISIZ: anon widget_kullanici çağırdı'; exception when insufficient_privilege then raise notice 'tamam: widget_kullanici dışarıya kapalı'; end $$;
reset role;
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select pg_temp.esit((select jsonb_array_length(public.widget_uyku((select kod from wk_b)) -> 'geceler')), 0, 'B''nin uyku özetinde A''nın geceleri yok');
select pg_temp.esit((select jsonb_array_length(public.widget_takvim((select kod from wk_b)) -> 'gorevler')), 0, 'B''nin takviminde A''nın görevleri yok');

-- ---- Web bildirimi: abonelik ve kuyruk ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select public.push_kaydet('https://web.push.apple.com/abc', 'p256-a', 'auth-a');
select public.bildirim_planla('odak', now() + interval '10 minutes', 'Odak bitti', 'Mola zamanı');
select public.bildirim_planla('odak', now() + interval '20 minutes', 'Odak bitti 2', 'Mola zamanı');
select public.bildirim_planla('gorev:1', now() + interval '1 day', 'Görev', '');
do $$
begin
  perform count(*) from public.bildirim_kuyrugu;
  raise exception 'BAŞARISIZ: kullanıcı kuyruğu doğrudan okudu';
exception when insufficient_privilege then raise notice 'tamam: kuyruğa doğrudan erişim yok';
end $$;
do $$
begin
  perform public.push_kaydet('http://kotu.example/x', 'p', 'a');
  raise exception 'BAŞARISIZ: https olmayan adres kabul edildi';
exception when check_violation then raise notice 'tamam: https olmayan abonelik adresi reddedilir';
end $$;
reset role;
select pg_temp.esit((select count(*) from public.bildirim_kuyrugu where user_id = '00000000-0000-0000-0000-00000000000a'), 2::bigint, 'aynı anahtar güncellenir, yeni anahtar eklenir');
select pg_temp.esit((select baslik from public.bildirim_kuyrugu where anahtar = 'odak'), 'Odak bitti 2', 'aynı anahtar son halini tutar');
-- Görev bildirimleri takvimle eşitlenir: listede olmayan silinir, odak bildirimi kalır
insert into public.bildirim_kuyrugu (user_id, anahtar, zaman, baslik) values
  ('00000000-0000-0000-0000-00000000000a', 'n123456', now() + interval '1 day', 'Eski sürüm görevi'),
  ('00000000-0000-0000-0000-00000000000a', 'n1', now() + interval '1 hour', 'Odak bitti'),
  ('00000000-0000-0000-0000-00000000000b', 'g:b', now() + interval '1 hour', 'B görevi');
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select public.bildirim_esitle(jsonb_build_array(
  jsonb_build_object('anahtar', 'g:1', 'zaman', now() + interval '1 day', 'baslik', 'Bir', 'govde', ''),
  jsonb_build_object('anahtar', 'g:2', 'zaman', now() + interval '2 days', 'baslik', 'İki', 'govde', ''),
  jsonb_build_object('anahtar', 'g:gecmis', 'zaman', now() - interval '1 hour', 'baslik', 'Geçmiş', 'govde', '')));
select public.bildirim_esitle(jsonb_build_array(
  jsonb_build_object('anahtar', 'g:2', 'zaman', now() + interval '3 days', 'baslik', 'İki yeni', 'govde', '')));
reset role;
select pg_temp.esit((select string_agg(anahtar || '=' || baslik, ',' order by anahtar collate "C") from public.bildirim_kuyrugu where user_id = '00000000-0000-0000-0000-00000000000a' and (anahtar like 'g:%' or anahtar like 'n%')), 'g:2=İki yeni,n1=Odak bitti', 'silinen ve eski görev bildirimleri kalkar, odak kalır');
select pg_temp.esit((select count(*) from public.bildirim_kuyrugu where anahtar = 'g:b'), 1::bigint, 'A''nın eşitlemesi B''nin bildirimine dokunmaz');
-- Gönderilmiş bildirim aynı saatle yeniden gelirse tekrar gitmez, saati değişirse gider
update public.bildirim_kuyrugu set gonderildi = true where anahtar = 'g:2';
create temp table eslik as select zaman from public.bildirim_kuyrugu where anahtar = 'g:2';
grant select on eslik to authenticated;
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select public.bildirim_esitle((select jsonb_build_array(jsonb_build_object('anahtar', 'g:2', 'zaman', zaman, 'baslik', 'İki')) from eslik));
reset role;
select pg_temp.esit((select gonderildi from public.bildirim_kuyrugu where anahtar = 'g:2'), true, 'gönderilmiş bildirim tekrar gitmez');
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select public.bildirim_esitle((select jsonb_build_array(jsonb_build_object('anahtar', 'g:2', 'zaman', zaman + interval '1 hour', 'baslik', 'İki')) from eslik));
reset role;
select pg_temp.esit((select gonderildi from public.bildirim_kuyrugu where anahtar = 'g:2'), false, 'saati değişen bildirim yeniden gider');
select pg_temp.esit((select has_function_privilege('anon', 'public.bildirim_esitle(jsonb)', 'execute')), false, 'anon bildirim eşitleyemez');
-- Başka kullanıcı aynı cihazla girerse abonelik ona geçer; kendi bildirimini iptal eder, başkasınınkini silemez
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select public.bildirim_iptal('odak');
reset role;
select pg_temp.esit((select count(*) from public.bildirim_kuyrugu where anahtar = 'odak'), 1::bigint, 'B, A''nın bildirimini iptal edemez');
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select public.push_kaydet('https://web.push.apple.com/abc', 'p256-b', 'auth-b');
reset role;
select pg_temp.esit((select user_id from public.push_abonelikleri where endpoint = 'https://web.push.apple.com/abc'), '00000000-0000-0000-0000-00000000000b'::uuid, 'aynı cihaz başka hesapla girince abonelik ona geçer');
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select public.push_birak('https://web.push.apple.com/abc');
reset role;
select pg_temp.esit((select count(*) from public.push_abonelikleri), 1::bigint, 'A, B''ye geçmiş aboneliği silemez');
set role authenticated;
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select pg_temp.esit(public.push_genel_anahtar(), null::text, 'anahtar henüz üretilmedi');
select pg_temp.esit(public.push_hazirla('https://kotu.example.com', 'anahtar-anahtar-anahtar-1'), false, 'zamanlayıcı yabancı adresi kabul etmez');
select pg_temp.esit(public.push_hazirla('https://abcd.supabase.co', 'kötü anahtar; drop'), false, 'zamanlayıcı bozuk anahtarı kabul etmez');
select pg_temp.esit(public.push_hazirla('https://abcd.supabase.co', 'eyJhbGciOiJIUzI1NiJ9.eyJyb2xlIjoiYW5vbiJ9.abc'), false, 'cron yoksa (test) zamanlayıcı kurulmaz, hata da vermez');
do $$
begin
  perform count(*) from public.push_anahtarlari;
  raise exception 'BAŞARISIZ: kullanıcı anahtar tablosunu okudu';
exception when insufficient_privilege then raise notice 'tamam: gizli bildirim anahtarı kullanıcıya kapalı';
end $$;
reset role;
set role service_role;
insert into public.push_anahtarlari (genel, ozel) values ('GENEL', 'OZEL');
reset role;
set role authenticated;
select pg_temp.esit(public.push_genel_anahtar(), 'GENEL', 'herkese açık anahtar okunur (gizli olan değil)');
reset role;
select pg_temp.esit((select (select count(*) from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = 'bildirim_planla' and has_function_privilege('anon', p.oid, 'execute'))), 0::bigint, 'anon bildirim planlayamaz');
set role authenticated;

-- ---- Odadan ayrılma ve hesap silme ----
select pg_temp.giris('00000000-0000-0000-0000-00000000000b');
select public.odadan_ayril((select id from oda));
select pg_temp.esit((select count(*) from public.odalarim()), 0::bigint, 'B odadan ayrıldı');
select pg_temp.giris('00000000-0000-0000-0000-00000000000a');
select public.hesabimi_sil();
reset role;
select pg_temp.esit((select count(*) from auth.users where id = '00000000-0000-0000-0000-00000000000a'), 0::bigint, 'hesap silindi');
select pg_temp.esit((select count(*) from public.kayitlar where user_id = '00000000-0000-0000-0000-00000000000a'), 0::bigint, 'hesapla birlikte kayıtlar silindi');
select pg_temp.esit((select count(*) from public.oda_uyeleri where oda_id = (select id from oda)), 18::bigint, 'oda diğer üyelerle duruyor');

\warn 'TÜM ŞEMA TESTLERİ GEÇTİ'
