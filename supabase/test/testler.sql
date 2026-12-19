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
