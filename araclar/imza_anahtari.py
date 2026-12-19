#!/usr/bin/env python3
"""APK imza anahtarını tek bir paroladan HER SEFERİNDE AYNI olacak şekilde üretir.

Neden: Telefondan dosya yüklemek zor. Bu yüzden GitHub Secrets'a sadece uzun
bir parola (IMZA_PAROLASI) konur; GitHub Actions her derlemede bu paroladan
aynı anahtarı üretip APK'yı imzalar. Anahtar depoya hiç girmez.

Kullanım: IMZA_PAROLASI=... python3 imza_anahtari.py cikti.p12
Çıktı: PKCS12 anahtar deposu; deponun parolası ekrana yazılmaz, aynı
paroladan türetilir (bkz. depo_parolasi).
"""
import hashlib
import os
import sys
import datetime

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.hazmat.primitives.serialization import pkcs12
from cryptography.x509.oid import NameOID

TUZ = b"kizilelma-apk-imza-v1"


class Akis:
    """Paroladan türetilen belirlenimci (deterministik) rastgele bayt akışı."""

    def __init__(self, tohum: bytes):
        self.tohum = tohum
        self.sayac = 0

    def bayt(self, n: int) -> bytes:
        cikti = b""
        while len(cikti) < n:
            cikti += hashlib.sha512(self.tohum + self.sayac.to_bytes(8, "big")).digest()
            self.sayac += 1
        return cikti[:n]

    def sayi(self, bit: int) -> int:
        return int.from_bytes(self.bayt(bit // 8), "big")


def asal_mi(n: int, akis: Akis, tur: int = 48) -> bool:
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for _ in range(tur):
        a = 2 + akis.sayi(1024) % (n - 3)
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = pow(x, 2, n)
            if x == n - 1:
                break
        else:
            return False
    return True


def asal_uret(akis: Akis, bit: int, e: int) -> int:
    while True:
        aday = akis.sayi(bit) | (0b11 << (bit - 2)) | 1
        if (aday - 1) % e != 0 and asal_mi(aday, akis):
            return aday


def anahtar_uret(parola: str):
    tohum = hashlib.scrypt(parola.encode("utf-8"), salt=TUZ, n=2**15, r=8, p=1,
                           maxmem=2**26, dklen=64)
    akis = Akis(tohum)
    e = 65537
    p = asal_uret(akis, 1536, e)
    q = asal_uret(akis, 1536, e)
    if p < q:
        p, q = q, p
    n = p * q
    phi = (p - 1) * (q - 1)
    d = pow(e, -1, phi)
    numaralar = rsa.RSAPrivateNumbers(
        p=p, q=q, d=d,
        dmp1=d % (p - 1), dmq1=d % (q - 1), iqmp=pow(q, -1, p),
        public_numbers=rsa.RSAPublicNumbers(e, n),
    )
    anahtar = numaralar.private_key()
    ad = x509.Name([
        x509.NameAttribute(NameOID.COMMON_NAME, "Kizilelma"),
        x509.NameAttribute(NameOID.ORGANIZATION_NAME, "Kizilelma"),
        x509.NameAttribute(NameOID.COUNTRY_NAME, "TR"),
    ])
    # Sabit seri numarası ve tarihler: sertifika her seferinde aynı olur.
    sertifika = (
        x509.CertificateBuilder()
        .subject_name(ad)
        .issuer_name(ad)
        .public_key(anahtar.public_key())
        .serial_number(1)
        .not_valid_before(datetime.datetime(2026, 1, 1, tzinfo=datetime.timezone.utc))
        .not_valid_after(datetime.datetime(2076, 1, 1, tzinfo=datetime.timezone.utc))
        .sign(anahtar, hashes.SHA256())
    )
    return anahtar, sertifika


def depo_parolasi(parola: str) -> str:
    return hashlib.sha256(("depo:" + parola).encode("utf-8")).hexdigest()[:32]


def main():
    parola = os.environ.get("IMZA_PAROLASI", "")
    if len(parola) < 20:
        sys.exit("IMZA_PAROLASI en az 20 karakter olmalı.")
    cikti = sys.argv[1]
    anahtar, sertifika = anahtar_uret(parola)
    sifre = depo_parolasi(parola).encode()
    veri = pkcs12.serialize_key_and_certificates(
        b"kizilelma", anahtar, sertifika, None,
        serialization.BestAvailableEncryption(sifre),
    )
    with open(cikti, "wb") as f:
        f.write(veri)
    parmak = sertifika.fingerprint(hashes.SHA256()).hex(":").upper()
    print("Imza sertifikasi SHA-256:", parmak)
    # Derleme özetine de yaz (Android geliştirici doğrulaması gerekirse lazım olur).
    ozet = os.environ.get("GITHUB_STEP_SUMMARY")
    if ozet:
        with open(ozet, "a") as f:
            f.write(f"İmza sertifikası SHA-256 parmak izi: `{parmak}`\n")
    # GitHub Actions'ta sonraki adımlara depo parolasını gizli olarak aktar.
    gh_env = os.environ.get("GITHUB_ENV")
    if gh_env:
        print(f"::add-mask::{sifre.decode()}")
        with open(gh_env, "a") as f:
            f.write(f"KIZILELMA_DEPO_PAROLASI={sifre.decode()}\n")


if __name__ == "__main__":
    main()
