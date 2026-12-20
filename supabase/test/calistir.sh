#!/bin/bash
# Şemayı boş bir PostgreSQL veritabanında test eder (bulut bilgisayarında).
# Kullanım: bash supabase/test/calistir.sh
set -e
DIZIN="$(cd "$(dirname "$0")" && pwd)"
VT=kizilelma_test
PSQL="psql -X -q -t -o /dev/null -v ON_ERROR_STOP=1"
# postgres kullanıcısı olarak çalıştır (root ise su, değilse sudo).
pg() { if [ "$(id -u)" = 0 ]; then su postgres -c "$1"; else sudo -u postgres bash -c "$1"; fi; }
pg "dropdb --if-exists $VT" >/dev/null
pg "createdb $VT"
# Dosyalar standart girdiden verilir: postgres kullanıcısı proje klasörünü
# okuyamayabilir (GitHub Actions'ta ev dizini başkalarına kapalı).
pg "$PSQL -d $VT" < "$DIZIN/taklit.sql"
pg "$PSQL -d $VT" < "$DIZIN/../schema.sql"
# Eski kurulumu taklit et: tablo adı sabit listeyle sınırlı. İkinci çalıştırma
# kuralı genişletmeli (testlerde 'klasorler' yazılabiliyor olmalı).
echo "alter table public.kayitlar drop constraint kayitlar_tablo_check;
alter table public.kayitlar add constraint kayitlar_tablo_check check (tablo in ('soru_kayitlari', 'defter_kayitlari'));" | pg "$PSQL -d $VT"
# İkinci kez çalıştırmak da hata vermemeli.
pg "$PSQL -d $VT" < "$DIZIN/../schema.sql"
pg "$PSQL -d $VT" < "$DIZIN/testler.sql"
