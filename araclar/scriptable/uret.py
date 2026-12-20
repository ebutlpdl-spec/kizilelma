#!/usr/bin/env python3
"""Kişisel Scriptable widget'larını üretir: ortak.js + her widget'ın kendi kodu.

Arkadaşlar her dosyayı ayrı kopyalayacağı için çıktı dosyaları kendi kendine yeter;
ortak kısmı değiştirirsen bu betiği çalıştır:  python3 araclar/scriptable/uret.py
"""
import os

DIZIN = os.path.dirname(os.path.abspath(__file__))
CIKTI = os.path.join(DIZIN, "..", "..", "scriptable")

BASLIKLAR = {
    "hedef": ("Kizilelma_Hedef.js", "Günlük hedef ve seri",
              "Gösterir: bugün ölçülen ve elle eklenen süre / günlük hedef, çalışma serisi, kalan dondurma hakkı.\n// Sadece bu bilgileri okur: soru sayıları, notlar, uyku saatleri okunmaz."),
    "gorevler": ("Kizilelma_Gorevler.js", "Bugünün görevleri",
                 "Gösterir: bugünün görevleri ve kaçının yapıldığı. Görevleri bu widget'tan işaretleyemezsin\n// (iPhone widget'ları dokunmayı desteklemez); işaretlemek için Kızılelma'yı aç.\n// Sadece görev başlığı, ders, saat ve süre okunur."),
    "takvim": ("Kizilelma_Takvim.js", "Takvim",
               "Gösterir: bu haftanın günleri (yeşil nokta: hepsi yapıldı, turuncu: yapılmayan var), sıradaki görevler,\n// bugün ve yarının görevleri. Sadece görev başlığı, ders, saat ve süre okunur."),
    "uyku": ("Kizilelma_Uyku.js", "Uyku",
             "Gösterir: yatış hedefi, uyku serisi ve son gecelerin yatış-kalkış çubukları.\n// Uyku saatlerin sadece senin widget'ında görünür; odada asla görünmez."),
}
ortak = open(os.path.join(DIZIN, "ortak.js"), encoding="utf-8").read()
for ad, (dosya, baslik, aciklama) in BASLIKLAR.items():
    govde = open(os.path.join(DIZIN, ad + ".js"), encoding="utf-8").read()
    metin = (f"// Kızılelma — {baslik} widget'ı (iPhone, Scriptable uygulaması için)\n"
             f"// Kurulum: docs/iPhone_Widget.md (widget kodu gerekir)\n// {aciklama}\n\n"
             + ortak.rstrip() + "\n\n" + govde.lstrip())
    with open(os.path.join(CIKTI, dosya), "w", encoding="utf-8") as f:
        f.write(metin)
    print("yazıldı:", dosya)
