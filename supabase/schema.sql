-- =====================================================================
-- KIZILELMA — Supabase veritabanı şeması
-- Supabase panelinde: SQL Editor > New query > bu dosyanın tamamını
-- yapıştır > Run. Birden fazla kez çalıştırmak güvenlidir (var olanları
-- bozmaz, eksikleri tamamlar).
--
-- Gizlilik ilkeleri:
--  * Kişisel tüm tablolarda Row Level Security (RLS) açık: herkes sadece
--    kendi satırlarını görür ve değiştirir.
--  * Oda verisi SADECE oda_tablosu(oda_id) fonksiyonundan okunur. Bu
--    fonksiyon soru sayısı, doğru/yanlış, not, defter, uyku saati gibi
--    bilgileri HİÇ döndürmez; kişinin gizlilik ayarlarına uyar.
--  * Odaya katılma sadece odaya_katil(kod) fonksiyonuyla (en fazla 20 kişi).
--  * Fotoğraflar özel (public olmayan) "fotograflar" alanında; herkes
--    sadece kendi klasörünü (kullanıcı kimliği) görür.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) PROFİL, AYARLAR, DURUM (kayıt olunca otomatik oluşur)
-- ---------------------------------------------------------------------

-- Odada görünen ad. E-posta hiçbir zaman odaya gösterilmez.
create table if not exists public.profiller (
  id uuid primary key references auth.users (id) on delete cascade,
  ad text not null default 'Öğrenci' check (char_length(ad) between 1 and 40),
  olusturuldu timestamptz not null default now()
);

-- Sunucunun bilmesi gereken ayarlar (günlük hedef ve oda gizliliği) ayrı
-- sütunlarda; diğer ayarlar "veri" içinde (anahtar -> değer).
create table if not exists public.ayarlar (
  user_id uuid primary key references auth.users (id) on delete cascade,
  gunluk_minimum_dk integer not null default 180 check (gunluk_minimum_dk between 15 and 720),
  oda_su_an_calisiyor boolean not null default true,   -- kişi kapatabilir
  oda_cikis_sayisi boolean not null default true,      -- kişi kapatabilir
  oda_deneme_neti boolean not null default false,      -- kişi açabilir
  veri jsonb not null default '{}'::jsonb check (pg_column_size(veri) < 16384),
  -- Cihazdaki ilk ayarlar sunucudakinden "yeni" sayılsın diye eski bir tarih.
  guncellendi timestamptz not null default '2000-01-01T00:00:00Z'
);
alter table public.ayarlar alter column guncellendi set default '2000-01-01T00:00:00Z';

-- Odada gösterilen anlık durum. Uygulama kendisi günceller.
create table if not exists public.durum (
  user_id uuid primary key references auth.users (id) on delete cascade,
  su_an_ders text check (char_length(su_an_ders) <= 40),
  seans_baslangic timestamptz,
  seans_bitis timestamptz,
  ortak_seans_id uuid,
  cikis_sayisi_bugun integer not null default 0 check (cikis_sayisi_bugun between 0 and 1000),
  cikis_gunu date,
  calisma_serisi integer not null default 0 check (calisma_serisi between 0 and 10000),
  uyku_serisi integer not null default 0 check (uyku_serisi between 0 and 10000),
  kalan_hak integer not null default 0 check (kalan_hak between 0 and 10),
  son_deneme_net numeric(6, 2),
  guncellendi timestamptz not null default now()
);

-- Eski kurulumlar için (tablo zaten varsa sütun sonradan eklenir).
alter table public.durum add column if not exists kalan_hak integer not null default 0
  check (kalan_hak between 0 and 10);

-- ---------------------------------------------------------------------
-- 2) KİŞİSEL KAYITLAR
-- ---------------------------------------------------------------------

-- Odak seansları ayrı tabloda: oda sıralaması bunlardan hesaplanır.
-- "elle = true" olanlar elle eklenen süredir; onlar da odada sayılır.
create table if not exists public.odak_seanslari (
  id text primary key check (char_length(id) <= 64),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  baslangic timestamptz not null,
  bitis timestamptz not null,
  olculen_sn integer not null check (olculen_sn between 0 and 43200),
  elle boolean not null default false,
  ders text check (char_length(ders) <= 40),
  gun date not null,
  cikis_sayisi integer not null default 0 check (cikis_sayisi between 0 and 1000),
  silindi boolean not null default false,
  guncellendi timestamptz not null default now(),
  sunucu_zamani timestamptz not null default now(),
  -- Ölçülen süre, seansın başı ile sonu arasındaki süreyi geçemez.
  constraint olculen_sure_mantikli check (
    elle or olculen_sn <= extract(epoch from (bitis - baslangic)) + 60
  )
);
create index if not exists odak_seanslari_kullanici_gun on public.odak_seanslari (user_id, gun);
create index if not exists odak_seanslari_cekme on public.odak_seanslari (user_id, sunucu_zamani);

-- Diğer kişisel kayıtlar tek tabloda (uygulamadaki tablo adı + JSON).
-- Soru kayıtları, defterler, denemeler, görevler, uyku... Hepsi sadece sahibine görünür.
create table if not exists public.kayitlar (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  -- Uygulamadaki tablo adı (küçük harf ve alt çizgi). Yeni bir tablo
  -- eklendiğinde bu dosyayı yeniden çalıştırmak gerekmesin diye liste değil.
  tablo text not null constraint kayitlar_tablo_check check (tablo ~ '^[a-z_]{1,40}$'),
  id text not null check (char_length(id) <= 200),
  veri jsonb not null default '{}'::jsonb check (pg_column_size(veri) < 65536),
  silindi boolean not null default false,
  guncellendi timestamptz not null default now(),
  sunucu_zamani timestamptz not null default now(),
  primary key (user_id, tablo, id)
);
create index if not exists kayitlar_cekme on public.kayitlar (user_id, sunucu_zamani);

-- Eski kurulumlarda tablo adı sabit bir listeyle sınırlıydı; yeni tablolar
-- (ör. defter klasörleri) gönderilebilsin diye kural genişletilir.
alter table public.kayitlar drop constraint if exists kayitlar_tablo_check;
alter table public.kayitlar add constraint kayitlar_tablo_check
  check (tablo ~ '^[a-z_]{1,40}$');

-- Her yazışta sunucu saatini koy: cihazlar "en son ne zaman çektim"e göre
-- sadece yenileri indirir (trafik tasarrufu). Daha eski bir düzenleme,
-- sunucudaki daha yeni hâlin üzerine yazamaz (en son düzenleyen kazanır).
create or replace function public.sunucu_zamani_yaz()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.guncellendi < old.guncellendi then
    return old;
  end if;
  new.sunucu_zamani := clock_timestamp();
  return new;
end;
$$;

drop trigger if exists kayitlar_zaman on public.kayitlar;
create trigger kayitlar_zaman before insert or update on public.kayitlar
  for each row execute function public.sunucu_zamani_yaz();

drop trigger if exists odak_zaman on public.odak_seanslari;
create trigger odak_zaman before insert or update on public.odak_seanslari
  for each row execute function public.sunucu_zamani_yaz();

-- Ayarlar için de: eski düzenleme yenisinin üzerine yazamaz.
create or replace function public.eski_yazmasin()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.guncellendi < old.guncellendi then
    return old;
  end if;
  return new;
end;
$$;

drop trigger if exists ayarlar_sira on public.ayarlar;
create trigger ayarlar_sira before update on public.ayarlar
  for each row execute function public.eski_yazmasin();

-- ---------------------------------------------------------------------
-- 3) ODALAR
-- ---------------------------------------------------------------------

create table if not exists public.odalar (
  id uuid primary key default gen_random_uuid(),
  ad text not null check (char_length(ad) between 1 and 40),
  davet_kodu text not null unique check (davet_kodu ~ '^[A-Z0-9]{6}$'),
  kuran uuid references auth.users (id) on delete set null,
  olusturuldu timestamptz not null default now()
);

create table if not exists public.oda_uyeleri (
  oda_id uuid not null references public.odalar (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  katildi timestamptz not null default now(),
  primary key (oda_id, user_id)
);
create index if not exists oda_uyeleri_kullanici on public.oda_uyeleri (user_id);

-- Birlikte seans: biri başlatır, odadakiler katılır.
create table if not exists public.ortak_seanslar (
  id uuid primary key default gen_random_uuid(),
  oda_id uuid not null references public.odalar (id) on delete cascade,
  baslatan uuid not null references auth.users (id) on delete cascade,
  baslatan_ad text not null,
  ders text check (char_length(ders) <= 40),
  sure_dk integer not null check (sure_dk between 5 and 240),
  baslangic timestamptz not null default now(),
  bitis timestamptz not null
);
create index if not exists ortak_seanslar_oda on public.ortak_seanslar (oda_id, bitis);

-- ---------------------------------------------------------------------
-- 4) ROW LEVEL SECURITY
-- ---------------------------------------------------------------------

alter table public.profiller enable row level security;
alter table public.ayarlar enable row level security;
alter table public.durum enable row level security;
alter table public.odak_seanslari enable row level security;
alter table public.kayitlar enable row level security;
alter table public.odalar enable row level security;
alter table public.oda_uyeleri enable row level security;
alter table public.ortak_seanslar enable row level security;

-- Kişisel tablolar: sadece kendi satırların.
drop policy if exists "kendi profilim" on public.profiller;
create policy "kendi profilim" on public.profiller for all to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

drop policy if exists "kendi ayarlarim" on public.ayarlar;
create policy "kendi ayarlarim" on public.ayarlar for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "kendi durumum" on public.durum;
create policy "kendi durumum" on public.durum for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "kendi seanslarim" on public.odak_seanslari;
create policy "kendi seanslarim" on public.odak_seanslari for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "kendi kayitlarim" on public.kayitlar;
create policy "kendi kayitlarim" on public.kayitlar for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Oda üyeliği yardımcı fonksiyonu (politikalarda döngüye girmemek için
-- tanımlayıcı yetkisiyle çalışır).
create or replace function public.oda_uyesi_mi(p_oda uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.oda_uyeleri u
    where u.oda_id = p_oda and u.user_id = (select auth.uid())
  );
$$;

-- Odalar: sadece üyesi olduğun odaların adı ve kodu görünür.
-- Ekleme/silme sadece fonksiyonlarla (aşağıda); doğrudan yazma izni yok.
drop policy if exists "uyesi oldugum odalar" on public.odalar;
create policy "uyesi oldugum odalar" on public.odalar for select to authenticated
  using (public.oda_uyesi_mi(id));

-- Üyelik satırları: sadece kendi üyeliklerin. Üye listesi oda_tablosu'ndan gelir.
drop policy if exists "kendi uyeliklerim" on public.oda_uyeleri;
create policy "kendi uyeliklerim" on public.oda_uyeleri for select to authenticated
  using (user_id = (select auth.uid()));

-- Birlikte seanslar: sadece odanın üyeleri görür. Başlatma fonksiyonla.
drop policy if exists "odamin ortak seanslari" on public.ortak_seanslar;
create policy "odamin ortak seanslari" on public.ortak_seanslar for select to authenticated
  using (public.oda_uyesi_mi(oda_id));

-- Tablo yetkileri. Supabase yeni projelerde tablolara uygulamanın erişim
-- iznini kendiliğinden vermeyebilir; bu yüzden izinler burada açıkça verilir.
-- Kimin hangi satırı göreceğini yukarıdaki kurallar (RLS) belirler.
grant usage on schema public to authenticated;
-- Kişisel tablolar: giriş yapmış kişi okur ve yazar (sadece kendi satırlarını).
grant select, insert, update, delete on public.profiller, public.ayarlar, public.durum,
  public.odak_seanslari, public.kayitlar to authenticated;
-- Oda tabloları: sadece okuma. Yazma yok (sadece fonksiyonlar).
grant select on public.odalar, public.oda_uyeleri, public.ortak_seanslar to authenticated;
revoke insert, update, delete on public.odalar, public.oda_uyeleri, public.ortak_seanslar from authenticated;
-- Giriş yapmamış (anon) kullanıcıların hiçbir tabloya erişimi yok.
revoke all on public.profiller, public.ayarlar, public.durum, public.odak_seanslari,
  public.kayitlar, public.odalar, public.oda_uyeleri, public.ortak_seanslar from anon;

-- ---------------------------------------------------------------------
-- 5) YENİ KULLANICI: profil, ayarlar ve durum satırları otomatik
-- ---------------------------------------------------------------------

create or replace function public.yeni_kullanici()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ad text := left(coalesce(nullif(trim(new.raw_user_meta_data ->> 'ad'), ''), 'Öğrenci'), 40);
begin
  insert into public.profiller (id, ad) values (new.id, v_ad) on conflict (id) do nothing;
  insert into public.ayarlar (user_id) values (new.id) on conflict (user_id) do nothing;
  insert into public.durum (user_id) values (new.id) on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists kullanici_olusunca on auth.users;
create trigger kullanici_olusunca after insert on auth.users
  for each row execute function public.yeni_kullanici();

-- ---------------------------------------------------------------------
-- 6) ODA FONKSİYONLARI
-- ---------------------------------------------------------------------

-- Türkiye saatine göre bugün.
create or replace function public.istanbul_bugun()
returns date
language sql
stable
set search_path = ''
as $$ select (now() at time zone 'Europe/Istanbul')::date; $$;

-- Oda kur: 6 karakterlik davet kodu üretir, kurucuyu üye yapar.
create or replace function public.oda_kur(p_ad text)
returns table (id uuid, ad text, davet_kodu text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
  v_harfler constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; -- karışan 0/O, 1/I yok
  v_kod text;
  v_oda uuid;
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  if (select count(*) from public.oda_uyeleri u where u.user_id = v_ben) >= 10 then
    raise exception 'En fazla 10 odada olabilirsin.' using errcode = 'P0001';
  end if;
  loop
    v_kod := '';
    for i in 1..6 loop
      v_kod := v_kod || substr(v_harfler, 1 + floor(random() * length(v_harfler))::int, 1);
    end loop;
    exit when not exists (select 1 from public.odalar o where o.davet_kodu = v_kod);
  end loop;
  insert into public.odalar (ad, davet_kodu, kuran)
    values (left(coalesce(nullif(trim(p_ad), ''), 'Çalışma odası'), 40), v_kod, v_ben)
    returning odalar.id into v_oda;
  insert into public.oda_uyeleri (oda_id, user_id) values (v_oda, v_ben);
  return query select o.id, o.ad, o.davet_kodu from public.odalar o where o.id = v_oda;
end;
$$;

-- Davet koduyla odaya katıl (en fazla 20 kişi).
create or replace function public.odaya_katil(p_kod text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
  v_oda uuid;
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  select o.id into v_oda from public.odalar o
    where o.davet_kodu = upper(regexp_replace(coalesce(p_kod, ''), '\s', '', 'g'))
    for update;
  if v_oda is null then
    raise exception 'Bu kodla bir oda bulunamadı.' using errcode = 'P0002';
  end if;
  if exists (select 1 from public.oda_uyeleri u where u.oda_id = v_oda and u.user_id = v_ben) then
    return v_oda;
  end if;
  if (select count(*) from public.oda_uyeleri u where u.oda_id = v_oda) >= 20 then
    raise exception 'Oda dolu (en fazla 20 kişi).' using errcode = 'P0001';
  end if;
  if (select count(*) from public.oda_uyeleri u where u.user_id = v_ben) >= 10 then
    raise exception 'En fazla 10 odada olabilirsin.' using errcode = 'P0001';
  end if;
  insert into public.oda_uyeleri (oda_id, user_id) values (v_oda, v_ben);
  return v_oda;
end;
$$;

-- Odadan ayrıl. Son kişi de ayrılınca oda silinir.
create or replace function public.odadan_ayril(p_oda uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.oda_uyeleri u where u.oda_id = p_oda and u.user_id = (select auth.uid());
  if not exists (select 1 from public.oda_uyeleri u where u.oda_id = p_oda) then
    delete from public.odalar o where o.id = p_oda;
  end if;
end;
$$;

-- Üyesi olduğum odalar.
create or replace function public.odalarim()
returns table (id uuid, ad text, davet_kodu text, uye_sayisi integer)
language sql
stable
security definer
set search_path = ''
as $$
  select o.id, o.ad, o.davet_kodu,
         (select count(*)::int from public.oda_uyeleri x where x.oda_id = o.id)
  from public.odalar o
  join public.oda_uyeleri u on u.oda_id = o.id and u.user_id = (select auth.uid())
  order by u.katildi;
$$;

-- Bir kişinin o gün kendine yazdığı çalışma hedefi (dakika); yazmadıysa null.
-- Sadece bu dosyadaki diğer fonksiyonlar çağırır; dışarıya kapalı.
create or replace function public.gunun_hedefi(p_kisi uuid, p_gun date)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select case when (k.veri ->> 'hedefDk') ~ '^[0-9]{1,4}$'
              then (k.veri ->> 'hedefDk')::integer end
  from public.kayitlar k
  where k.user_id = p_kisi and k.tablo = 'gunluk_hedefler'
    and k.id = p_gun::text and not k.silindi
$$;
revoke all on function public.gunun_hedefi(uuid, date) from public, anon, authenticated;

-- ODA TABLOSU: oda verisinin okunduğu TEK yer.
-- Sadece odanın üyelerine sonuç döndürür. Soru sayısı, doğru/yanlış,
-- konu, defter, not, takvim ve uyku saati bilgisi DÖNDÜRMEZ.
-- Süreler sadece odak modunda ÖLÇÜLEN seanslardan (elle eklenenler hariç).
create or replace function public.oda_tablosu(p_oda uuid)
returns table (
  user_id uuid,
  ad text,
  ben boolean,
  bugun_dk integer,
  hafta_dk integer,
  calisma_serisi integer,
  uyku_serisi integer,
  hedefe_ulasti boolean,
  calisiyor_ders text,     -- null: çalışmıyor ya da kişi gizledi
  calisiyor_dk integer,
  ortak_seans_id uuid,
  cikis_sayisi integer,    -- null: kişi gizledi
  son_deneme_net numeric   -- null: kişi açmadı
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_bugun date := public.istanbul_bugun();
  v_hafta_basi date := date_trunc('week', public.istanbul_bugun())::date; -- pazartesi
begin
  if not public.oda_uyesi_mi(p_oda) then
    raise exception 'Bu odanın üyesi değilsin.' using errcode = '42501';
  end if;
  return query
  with uyeler as (
    select u.user_id from public.oda_uyeleri u where u.oda_id = p_oda
  ), sureler as (
    select s.user_id,
           coalesce(sum(s.olculen_sn) filter (where s.gun = v_bugun), 0) / 60 as bugun,
           coalesce(sum(s.olculen_sn), 0) / 60 as hafta
    from public.odak_seanslari s
    join uyeler on uyeler.user_id = s.user_id
    -- Odak modunda ölçülen ve elle eklenen süre birlikte sayılır.
    where s.silindi = false and s.gun between v_hafta_basi and v_bugun
    group by s.user_id
  )
  select
    m.user_id,
    coalesce(p.ad, 'Öğrenci'),
    m.user_id = (select auth.uid()),
    coalesce(sr.bugun, 0)::int,
    coalesce(sr.hafta, 0)::int,
    coalesce(d.calisma_serisi, 0),
    coalesce(d.uyku_serisi, 0),
    -- Hedef: kişinin bugün yazdığı hedef; yazmadıysa en az hedefi (Ayarlar).
    coalesce(sr.bugun, 0) >= coalesce(
      public.gunun_hedefi(m.user_id, v_bugun), a.gunluk_minimum_dk, 180),
    case when coalesce(a.oda_su_an_calisiyor, true) and d.su_an_ders is not null
              and d.seans_bitis > now() - interval '10 minutes'
         then d.su_an_ders end,
    case when coalesce(a.oda_su_an_calisiyor, true) and d.su_an_ders is not null
              and d.seans_bitis > now() - interval '10 minutes'
         then greatest(0, (extract(epoch from (now() - d.seans_baslangic)) / 60)::int) end,
    case when coalesce(a.oda_su_an_calisiyor, true) and d.seans_bitis > now() - interval '10 minutes'
         then d.ortak_seans_id end,
    case when coalesce(a.oda_cikis_sayisi, true)
         then case when d.cikis_gunu = v_bugun then d.cikis_sayisi_bugun else 0 end end,
    case when coalesce(a.oda_deneme_neti, false) then d.son_deneme_net end
  from uyeler m
  left join public.profiller p on p.id = m.user_id
  left join public.ayarlar a on a.user_id = m.user_id
  left join public.durum d on d.user_id = m.user_id
  left join sureler sr on sr.user_id = m.user_id
  order by coalesce(sr.hafta, 0) desc, coalesce(sr.bugun, 0) desc, coalesce(p.ad, '');
end;
$$;

-- Birlikte seans başlat: odadaki herkes görür ve katılabilir.
create or replace function public.ortak_seans_baslat(p_oda uuid, p_sure_dk integer, p_ders text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
  v_id uuid;
begin
  if not public.oda_uyesi_mi(p_oda) then
    raise exception 'Bu odanın üyesi değilsin.' using errcode = '42501';
  end if;
  -- Aynı kişinin aynı odada aynı anda tek bir açık ortak seansı olur.
  update public.ortak_seanslar o set bitis = now()
    where o.oda_id = p_oda and o.baslatan = v_ben and o.bitis > now();
  insert into public.ortak_seanslar (oda_id, baslatan, baslatan_ad, ders, sure_dk, bitis)
  values (
    p_oda, v_ben,
    coalesce((select p.ad from public.profiller p where p.id = v_ben), 'Öğrenci'),
    left(nullif(trim(p_ders), ''), 40), p_sure_dk,
    now() + make_interval(mins => p_sure_dk)
  )
  returning id into v_id;
  -- Eski seansları temizle (alan kaplamasın).
  delete from public.ortak_seanslar o where o.bitis < now() - interval '1 day';
  return v_id;
end;
$$;

-- Hesabımı sil: tüm verilerim (bağlı tablolarla birlikte) silinir.
-- Fotoğraf dosyaları uygulama tarafından ayrıca silinir.
create or replace function public.hesabimi_sil()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
  v_odalar uuid[];
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  select array_agg(u.oda_id) into v_odalar from public.oda_uyeleri u where u.user_id = v_ben;
  delete from auth.users where id = v_ben;
  -- Boş kalan odaları sil.
  delete from public.odalar o
    where o.id = any (coalesce(v_odalar, '{}'))
      and not exists (select 1 from public.oda_uyeleri u where u.oda_id = o.id);
end;
$$;

-- Fonksiyonlar sadece giriş yapmış kullanıcılara açık.
revoke all on function public.oda_uyesi_mi(uuid) from public, anon;
revoke all on function public.oda_kur(text) from public, anon;
revoke all on function public.odaya_katil(text) from public, anon;
revoke all on function public.odadan_ayril(uuid) from public, anon;
revoke all on function public.odalarim() from public, anon;
revoke all on function public.oda_tablosu(uuid) from public, anon;
revoke all on function public.ortak_seans_baslat(uuid, integer, text) from public, anon;
revoke all on function public.hesabimi_sil() from public, anon;
revoke all on function public.yeni_kullanici() from public, anon, authenticated;
grant execute on function public.oda_uyesi_mi(uuid) to authenticated;
grant execute on function public.oda_kur(text) to authenticated;
grant execute on function public.odaya_katil(text) to authenticated;
grant execute on function public.odadan_ayril(uuid) to authenticated;
grant execute on function public.odalarim() to authenticated;
grant execute on function public.oda_tablosu(uuid) to authenticated;
grant execute on function public.ortak_seans_baslat(uuid, integer, text) to authenticated;
grant execute on function public.hesabimi_sil() to authenticated;

-- ---------------------------------------------------------------------
-- 6b) iPHONE WIDGET'I (Scriptable): kişisel özet, widget koduyla
-- Widget giriş yapamaz, bu yüzden kişiye özel uzun bir "widget kodu" verilir.
-- Sunucuda kodun kendisi değil, SHA-256 özeti saklanır. Kod sızarsa Kızılelma'da
-- "Kodu yenile" ile eskisi iptal olur. Kodla SADECE widget_ozeti() çağrılabilir:
-- bugünkü süre, hedef, seri, dondurma hakkı ve bugünün görevleri döner.
-- Soru sayıları, defterler, notlar, uyku saatleri, denemeler dönmez.
-- ---------------------------------------------------------------------
create table if not exists public.widget_kodlari (
  user_id uuid primary key references auth.users (id) on delete cascade,
  kod_ozeti text not null unique,
  olusturuldu timestamptz not null default now()
);
alter table public.widget_kodlari enable row level security;
-- Politika yok ve izin yok: tabloya sadece aşağıdaki fonksiyonlar dokunur.
revoke all on public.widget_kodlari from anon, authenticated;

-- Yeni kod üretir (eskisi iptal olur). Kodun kendisi sadece bu çağrının cevabında görünür.
create or replace function public.widget_kodu_yenile()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
  v_kod text;
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  v_kod := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
  insert into public.widget_kodlari (user_id, kod_ozeti)
  values (v_ben, encode(sha256(convert_to(v_kod, 'utf8')), 'hex'))
  on conflict (user_id) do update set kod_ozeti = excluded.kod_ozeti, olusturuldu = now();
  return v_kod;
end;
$$;

-- Kodu iptal eder (widget'lar çalışmaz olur).
create or replace function public.widget_kodu_iptal()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  delete from public.widget_kodlari where user_id = (select auth.uid());
end;
$$;

-- Widget'ın okuduğu özet. Giriş gerekmez, kod gerekir.
create or replace function public.widget_ozeti(p_kod text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_k uuid;
  v_bugun date := public.istanbul_bugun();
begin
  select w.user_id into v_k from public.widget_kodlari w
    where w.kod_ozeti = encode(sha256(convert_to(coalesce(p_kod, ''), 'utf8')), 'hex');
  if v_k is null then
    raise exception 'Widget kodu geçersiz.' using errcode = '28000';
  end if;
  return jsonb_build_object(
    'gun', v_bugun,
    'bugun_olculen_dk', coalesce((
      select sum(o.olculen_sn) from public.odak_seanslari o
      where o.user_id = v_k and o.gun = v_bugun and not o.silindi), 0) / 60,  -- ölçülen + elle eklenen
    'hedef_dk', coalesce(public.gunun_hedefi(v_k, v_bugun),
      (select a.gunluk_minimum_dk from public.ayarlar a where a.user_id = v_k)),
    'seri', coalesce((select d.calisma_serisi from public.durum d where d.user_id = v_k), 0),
    'kalan_hak', coalesce((select d.kalan_hak from public.durum d where d.user_id = v_k), 0),
    'gorevler', coalesce((
      select jsonb_agg(jsonb_build_object(
        'baslik', g.veri ->> 'baslik',
        'ders', g.veri ->> 'ders',
        'saat_dk', (g.veri ->> 'saatDk')::integer,
        'sure_dk', (g.veri ->> 'sureDk')::integer,
        'yapildi', coalesce((g.veri ->> 'yapildi') = 'true', false),
        'aktarildi', coalesce(nullif(g.veri ->> 'ilkTarih', ''), g.veri ->> 'tarih') <> (g.veri ->> 'tarih')
      ) order by (g.veri ->> 'saatDk')::integer nulls last, g.veri ->> 'baslik')
      from (
        select k.veri from public.kayitlar k
        where k.user_id = v_k and k.tablo = 'gorevler' and not k.silindi
          and k.veri ->> 'tarih' = v_bugun::text
          and coalesce((k.veri ->> 'etkinlik') = 'true', false) = false
        order by (k.veri ->> 'saatDk')::integer nulls last, k.veri ->> 'baslik'
        limit 40) g), '[]'::jsonb)
  );
end;
$$;

-- Kodun sahibini bulur (sadece diğer widget fonksiyonları çağırır; dışarıya kapalı).
create or replace function public.widget_kullanici(p_kod text)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_k uuid;
begin
  select w.user_id into v_k from public.widget_kodlari w
    where w.kod_ozeti = encode(sha256(convert_to(coalesce(p_kod, ''), 'utf8')), 'hex');
  if v_k is null then
    raise exception 'Widget kodu geçersiz.' using errcode = '28000';
  end if;
  return v_k;
end;
$$;

-- Uygulamadaki zaman damgaları (milisaniye ya da metin) -> timestamptz
create or replace function public.widget_zaman(j jsonb)
returns timestamptz
language sql
immutable
set search_path = ''
as $$
  select case jsonb_typeof(j)
    when 'number' then to_timestamp((j #>> '{}')::numeric / 1000.0)
    when 'string' then (j #>> '{}')::timestamptz
  end;
$$;

-- Takvim widget'ı: bu haftanın (Pazartesi-Pazar) her günü için görev sayıları,
-- bugünün ve yarının görevleri. Etkinlikler (uyku, okul gibi işaretlenmeyenler) hariç.
create or replace function public.widget_takvim(p_kod text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_k uuid := public.widget_kullanici(p_kod);
  v_bugun date := public.istanbul_bugun();
  v_hafta date := public.istanbul_bugun() - (extract(isodow from public.istanbul_bugun())::int - 1);
begin
  return jsonb_build_object(
    'gun', v_bugun,
    'hafta', coalesce((
      select jsonb_agg(jsonb_build_object(
        'tarih', d::date,
        'toplam', (select count(*) from public.kayitlar k
          where k.user_id = v_k and k.tablo = 'gorevler' and not k.silindi
            and k.veri ->> 'tarih' = d::date::text and coalesce((k.veri ->> 'etkinlik') = 'true', false) = false),
        'yapilan', (select count(*) from public.kayitlar k
          where k.user_id = v_k and k.tablo = 'gorevler' and not k.silindi
            and k.veri ->> 'tarih' = d::date::text and coalesce((k.veri ->> 'etkinlik') = 'true', false) = false
            and coalesce((k.veri ->> 'yapildi') = 'true', false))
      ) order by d)
      from generate_series(v_hafta, v_hafta + 6, interval '1 day') d), '[]'::jsonb),
    'gorevler', coalesce((
      select jsonb_agg(jsonb_build_object(
        'tarih', g.veri ->> 'tarih',
        'baslik', g.veri ->> 'baslik',
        'ders', g.veri ->> 'ders',
        'saat_dk', (g.veri ->> 'saatDk')::integer,
        'sure_dk', (g.veri ->> 'sureDk')::integer,
        'yapildi', coalesce((g.veri ->> 'yapildi') = 'true', false)
      ) order by g.veri ->> 'tarih', (g.veri ->> 'saatDk')::integer nulls last, g.veri ->> 'baslik')
      from (
        select k.veri from public.kayitlar k
        where k.user_id = v_k and k.tablo = 'gorevler' and not k.silindi
          and k.veri ->> 'tarih' in (v_bugun::text, (v_bugun + 1)::text)
          and coalesce((k.veri ->> 'etkinlik') = 'true', false) = false
        order by k.veri ->> 'tarih', (k.veri ->> 'saatDk')::integer nulls last, k.veri ->> 'baslik'
        limit 40) g), '[]'::jsonb)
  );
end;
$$;

-- Uyku widget'ı: hedefler, uyku serisi ve son 7 gecenin yatış/kalkış dakikaları.
-- Bu bilgiler sadece kişinin kendi widget'ına gider; oda_tablosu uyku saati döndürmez.
create or replace function public.widget_uyku(p_kod text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_k uuid := public.widget_kullanici(p_kod);
  v_ayar jsonb := coalesce((select a.veri from public.ayarlar a where a.user_id = v_k), '{}'::jsonb);
  v_yatis integer := coalesce(nullif(v_ayar ->> 'uyku_yatis_dk', '')::integer, 23 * 60 + 30);
  v_kalkis integer := coalesce(nullif(v_ayar ->> 'uyku_kalkis_dk', '')::integer, 6 * 60 + 30);
  v_tol integer := coalesce(nullif(v_ayar ->> 'uyku_tolerans_dk', '')::integer, 30);
begin
  return jsonb_build_object(
    'gun', public.istanbul_bugun(),
    'seri', coalesce((select d.uyku_serisi from public.durum d where d.user_id = v_k), 0),
    'kalan_hak', coalesce((select d.kalan_hak from public.durum d where d.user_id = v_k), 0),
    'hedef_yatis_dk', v_yatis,
    'hedef_kalkis_dk', v_kalkis,
    'tolerans_dk', v_tol,
    'geceler', coalesce((
      select jsonb_agg(x order by x ->> 'gece') from (
        select jsonb_build_object(
          'gece', k.veri ->> 'gece',
          'yatis_dk', (extract(hour from y at time zone 'Europe/Istanbul') * 60 + extract(minute from y at time zone 'Europe/Istanbul'))::int,
          'kalkis_dk', (extract(hour from c at time zone 'Europe/Istanbul') * 60 + extract(minute from c at time zone 'Europe/Istanbul'))::int,
          'sure_dk', round(extract(epoch from (c - y)) / 60)::int,
          'hedefte',
            least(abs(((extract(hour from y at time zone 'Europe/Istanbul') * 60 + extract(minute from y at time zone 'Europe/Istanbul'))::int) - v_yatis),
                  1440 - abs(((extract(hour from y at time zone 'Europe/Istanbul') * 60 + extract(minute from y at time zone 'Europe/Istanbul'))::int) - v_yatis)) <= v_tol
            and least(abs(((extract(hour from c at time zone 'Europe/Istanbul') * 60 + extract(minute from c at time zone 'Europe/Istanbul'))::int) - v_kalkis),
                  1440 - abs(((extract(hour from c at time zone 'Europe/Istanbul') * 60 + extract(minute from c at time zone 'Europe/Istanbul'))::int) - v_kalkis)) <= v_tol
        ) as x
        from public.kayitlar k
        cross join lateral (select public.widget_zaman(k.veri -> 'yatis') as y, public.widget_zaman(k.veri -> 'kalkis') as c) z
        where k.user_id = v_k and k.tablo = 'uyku_kayitlari' and not k.silindi
          and y is not null and c is not null and k.veri ->> 'gece' is not null
        order by k.veri ->> 'gece' desc
        limit 7) son), '[]'::jsonb)
  );
end;
$$;

revoke all on function public.widget_kullanici(text) from public, anon, authenticated;
revoke all on function public.widget_zaman(jsonb) from public, anon, authenticated;
revoke all on function public.widget_takvim(text) from public;
revoke all on function public.widget_uyku(text) from public;
grant execute on function public.widget_takvim(text) to anon, authenticated;
grant execute on function public.widget_uyku(text) to anon, authenticated;

revoke all on function public.widget_kodu_yenile() from public, anon;
revoke all on function public.widget_kodu_iptal() from public, anon;
revoke all on function public.widget_ozeti(text) from public;
grant execute on function public.widget_kodu_yenile() to authenticated;
grant execute on function public.widget_kodu_iptal() to authenticated;
grant execute on function public.widget_ozeti(text) to anon, authenticated;

-- ---------------------------------------------------------------------
-- 6c) WEB BİLDİRİMİ (iPhone'da uygulama kapalıyken de bildirim)
-- Telefon bir "abonelik" üretir (push_abonelikleri). Uygulama, gelecekteki bildirimleri
-- (odak bitişi, görev hatırlatıcısı) bildirim_kuyrugu'na yazar. Zamanı gelenleri
-- "push-gonder" Edge Function'ı dakikada bir gönderir (supabase/functions/push-gonder).
-- Elle anahtar ya da zamanlayıcı girilmez: anahtarları fonksiyon üretir, zamanlayıcıyı
-- uygulama ilk "bildirimleri aç"ta push_hazirla() ile kurar.
-- Herkes sadece KENDİ cihazlarına bildirim planlayabilir. Tablolara doğrudan erişim yok;
-- sadece aşağıdaki fonksiyonlar kullanılır.
-- ---------------------------------------------------------------------
create table if not exists public.push_abonelikleri (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  endpoint text not null unique check (endpoint like 'https://%' and char_length(endpoint) <= 1000),
  p256dh text not null check (char_length(p256dh) <= 200),
  auth text not null check (char_length(auth) <= 100),
  olusturuldu timestamptz not null default now()
);
create index if not exists push_abonelikleri_kullanici on public.push_abonelikleri (user_id);

create table if not exists public.bildirim_kuyrugu (
  user_id uuid not null references auth.users (id) on delete cascade,
  anahtar text not null check (char_length(anahtar) <= 64),
  zaman timestamptz not null,
  baslik text not null check (char_length(baslik) <= 80),
  govde text not null default '' check (char_length(govde) <= 200),
  gonderildi boolean not null default false,
  primary key (user_id, anahtar)
);
create index if not exists bildirim_kuyrugu_zaman on public.bildirim_kuyrugu (zaman) where not gonderildi;

alter table public.push_abonelikleri enable row level security;
alter table public.bildirim_kuyrugu enable row level security;
-- Politika yok: kullanıcılar tablolara doğrudan dokunamaz.
revoke all on public.push_abonelikleri, public.bildirim_kuyrugu from anon, authenticated;
-- Gönderen Edge Function service_role ile çalışır.
grant select, insert, update, delete on public.push_abonelikleri, public.bildirim_kuyrugu to service_role;

-- Bu cihazın aboneliğini kaydeder (aynı cihaz başka hesapla girerse hesap değişir).
create or replace function public.push_kaydet(p_endpoint text, p_p256dh text, p_auth text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  insert into public.push_abonelikleri (user_id, endpoint, p256dh, auth)
  values (v_ben, p_endpoint, p_p256dh, p_auth)
  on conflict (endpoint) do update
    set user_id = excluded.user_id, p256dh = excluded.p256dh, auth = excluded.auth, olusturuldu = now();
  -- Bir kişi en çok 10 cihaz tutabilir; en eskiler silinir.
  delete from public.push_abonelikleri
  where user_id = v_ben and id in (
    select id from public.push_abonelikleri where user_id = v_ben
    order by olusturuldu desc offset 10);
end;
$$;

-- Bu cihazın aboneliğini siler.
create or replace function public.push_birak(p_endpoint text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  delete from public.push_abonelikleri where user_id = (select auth.uid()) and endpoint = p_endpoint;
end;
$$;

-- Bir bildirimi planlar ya da aynı anahtarla günceller. En çok 300 bekleyen bildirim,
-- en fazla 60 gün ilerisi.
create or replace function public.bildirim_planla(p_anahtar text, p_zaman timestamptz, p_baslik text, p_govde text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  if p_zaman > now() + interval '60 days' then
    return;
  end if;
  if (select count(*) from public.bildirim_kuyrugu where user_id = v_ben and not gonderildi) >= 300
     and not exists (select 1 from public.bildirim_kuyrugu where user_id = v_ben and anahtar = p_anahtar) then
    return;
  end if;
  insert into public.bildirim_kuyrugu (user_id, anahtar, zaman, baslik, govde)
  values (v_ben, p_anahtar, p_zaman, left(p_baslik, 80), left(coalesce(p_govde, ''), 200))
  on conflict (user_id, anahtar) do update
    set zaman = excluded.zaman, baslik = excluded.baslik, govde = excluded.govde, gonderildi = false;
end;
$$;

create or replace function public.bildirim_iptal(p_anahtar text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  delete from public.bildirim_kuyrugu where user_id = (select auth.uid()) and anahtar = p_anahtar;
end;
$$;

-- Bekleyen GÖREV bildirimlerinin tamamını uygulamanın güncel listesiyle değiştirir:
-- listede olmayan (silinen, yapılan, taşınan) görevin bildirimi silinir. Odak, mola ve
-- sabah alarmı bildirimlerine dokunmaz. Eski sürümlerin görev anahtarları (n1000 ve
-- üstü) da temizlenir. En yakın 250 bildirim tutulur.
create or replace function public.bildirim_esitle(p_liste jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ben uuid := (select auth.uid());
begin
  if v_ben is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  if jsonb_typeof(p_liste) is distinct from 'array' then
    raise exception 'Liste bekleniyor.' using errcode = '22023';
  end if;
  delete from public.bildirim_kuyrugu k
  where k.user_id = v_ben and not k.gonderildi
    and (k.anahtar like 'g:%' or k.anahtar ~ '^n[0-9]{4,}$')
    and not exists (
      select 1 from jsonb_array_elements(p_liste) e where e ->> 'anahtar' = k.anahtar);
  insert into public.bildirim_kuyrugu as k (user_id, anahtar, zaman, baslik, govde)
  select v_ben, y.anahtar, y.zaman, left(y.baslik, 80), left(coalesce(y.govde, ''), 200)
  from (
    select distinct on (l.anahtar) l.anahtar, l.zaman, l.baslik, l.govde
    from jsonb_to_recordset(p_liste) as l(anahtar text, zaman timestamptz, baslik text, govde text)
    where l.anahtar like 'g:%' and char_length(l.anahtar) <= 64 and l.baslik is not null
      and l.zaman > now() and l.zaman <= now() + interval '60 days'
    order by l.anahtar, l.zaman
  ) y
  order by y.zaman
  limit 250
  on conflict (user_id, anahtar) do update
    set zaman = excluded.zaman, baslik = excluded.baslik, govde = excluded.govde,
        -- Az önce gönderilmiş bildirim aynı saatle yeniden gelirse ikinci kez gitmesin.
        gonderildi = k.gonderildi and k.zaman = excluded.zaman;
end;
$$;

-- Bildirim anahtar çifti (VAPID). Edge Function ilk çalışınca kendisi üretip buraya yazar;
-- kimse elle anahtar girmez. Gizli anahtarı sadece service_role (Edge Function) okur.
create table if not exists public.push_anahtarlari (
  id integer primary key default 1 check (id = 1),
  genel text not null,
  ozel text not null,
  olusturuldu timestamptz not null default now()
);
alter table public.push_anahtarlari enable row level security;
revoke all on public.push_anahtarlari from anon, authenticated;
grant select, insert, update on public.push_anahtarlari to service_role;

-- Uygulamanın abone olurken kullandığı herkese açık anahtar (henüz üretilmediyse boş).
create or replace function public.push_genel_anahtar()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select genel from public.push_anahtarlari where id = 1;
$$;

-- Dakikalık zamanlayıcı (pg_cron + pg_net). Supabase'de bu eklentiler hazır gelir.
-- Test veritabanında yoksa sessizce atlanır.
do $$
begin
  create extension if not exists pg_cron;
  create extension if not exists pg_net with schema extensions;
exception when others then
  raise notice 'pg_cron / pg_net kurulamadı (Supabase dışında normal): %', sqlerrm;
end $$;

-- Zamanlayıcıyı kurar: her dakika push-gonder fonksiyonunu çağırır. Sunucu adresi ve
-- herkese açık (anon) anahtar uygulamadan gelir (ikisi de zaten uygulamanın içinde,
-- gizli değil). Sadece *.supabase.co adresi kabul edilir. Eklenti yoksa bir şey yapmaz.
create or replace function public.push_hazirla(p_sunucu text, p_anon text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'Giriş yapmalısın.' using errcode = '28000';
  end if;
  if p_sunucu is null or p_sunucu !~ '^https://[a-z0-9-]+\.supabase\.co$' then
    return false;
  end if;
  if p_anon is null or char_length(p_anon) not between 20 and 2000 or p_anon !~ '^[A-Za-z0-9._-]+$' then
    return false;
  end if;
  if to_regnamespace('cron') is null or to_regnamespace('net') is null then
    return false;
  end if;
  execute format(
    'select cron.schedule(%L, %L, %L)',
    'kizilelma-push',
    '* * * * *',
    format(
      'select net.http_post(url := %L, headers := jsonb_build_object(%L, %L, %L, %L), body := %L::jsonb)',
      p_sunucu || '/functions/v1/push-gonder',
      'Authorization', 'Bearer ' || p_anon,
      'Content-Type', 'application/json',
      '{}'
    )
  );
  return true;
end;
$$;

revoke all on function public.push_kaydet(text, text, text) from public, anon;
revoke all on function public.push_birak(text) from public, anon;
revoke all on function public.bildirim_planla(text, timestamptz, text, text) from public, anon;
revoke all on function public.bildirim_iptal(text) from public, anon;
revoke all on function public.bildirim_esitle(jsonb) from public, anon;
grant execute on function public.bildirim_esitle(jsonb) to authenticated;
grant execute on function public.push_kaydet(text, text, text) to authenticated;
revoke all on function public.push_genel_anahtar() from public, anon;
revoke all on function public.push_hazirla(text, text) from public, anon;
grant execute on function public.push_genel_anahtar() to authenticated;
grant execute on function public.push_hazirla(text, text) to authenticated;
grant execute on function public.push_birak(text) to authenticated;
grant execute on function public.bildirim_planla(text, timestamptz, text, text) to authenticated;
grant execute on function public.bildirim_iptal(text) to authenticated;

-- ---------------------------------------------------------------------
-- 7) CANLI GÜNCELLEME (Realtime): sadece birlikte seanslar
-- Uygulama bunu sadece oda ekranı açıkken dinler.
-- ---------------------------------------------------------------------
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'ortak_seanslar'
     ) then
    alter publication supabase_realtime add table public.ortak_seanslar;
  end if;
end;
$$;

-- ---------------------------------------------------------------------
-- 8) FOTOĞRAFLAR: özel depolama alanı, herkes sadece kendi klasörü
-- Dosya yolu: <kullanıcı kimliği>/<kayıt kimliği>.jpg  (en fazla 1 MB, JPEG)
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotograflar', 'fotograflar', false, 1048576, array['image/jpeg'])
on conflict (id) do update
  set public = false, file_size_limit = 1048576, allowed_mime_types = array['image/jpeg'];

drop policy if exists "kendi fotograflarim okuma" on storage.objects;
create policy "kendi fotograflarim okuma" on storage.objects for select to authenticated
  using (bucket_id = 'fotograflar' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "kendi fotograflarim ekleme" on storage.objects;
create policy "kendi fotograflarim ekleme" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotograflar' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "kendi fotograflarim guncelleme" on storage.objects;
create policy "kendi fotograflarim guncelleme" on storage.objects for update to authenticated
  using (bucket_id = 'fotograflar' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'fotograflar' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "kendi fotograflarim silme" on storage.objects;
create policy "kendi fotograflarim silme" on storage.objects for delete to authenticated
  using (bucket_id = 'fotograflar' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- Bitti. "Success. No rows returned" yazısını görüyorsan şema kuruldu.
