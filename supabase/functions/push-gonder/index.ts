// Kızılelma: zamanı gelen bildirimleri iPhone/Android tarayıcılarına gönderir (Web Push).
// pg_cron bu fonksiyonu dakikada bir çağırır. Kurulum: docs/Kizilelma_Bildirim_Kurulumu.pdf
//
// Gizli değerler Supabase'in "Secrets" bölümünde durur, depoda DEĞİL:
//   VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY, VAPID_KONU (örn. https://kullanici.github.io/kizilelma/)
// SUPABASE_URL ve SUPABASE_SERVICE_ROLE_KEY Supabase tarafından kendiliğinden verilir.
import { createClient } from "npm:@supabase/supabase-js@2";
import webpush from "npm:web-push@3.6.7";

// Sadece bilinen tarayıcı bildirim sunucularına gönderilir (kötüye kullanıma karşı).
const IZINLI_SUNUCULAR = [
  /^fcm\.googleapis\.com$/,
  /(^|\.)push\.apple\.com$/,
  /(^|\.)push\.services\.mozilla\.com$/,
  /(^|\.)notify\.windows\.com$/,
];
const COK_GEC_MS = 2 * 60 * 60 * 1000; // 2 saatten eski bildirimler gönderilmez
const TEMIZLIK_MS = 24 * 60 * 60 * 1000;

function izinliMi(adres: string): boolean {
  try {
    const u = new URL(adres);
    return u.protocol === "https:" && IZINLI_SUNUCULAR.some((r) => r.test(u.hostname));
  } catch {
    return false;
  }
}

Deno.serve(async () => {
  const url = Deno.env.get("SUPABASE_URL");
  const anahtar = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const vapidGenel = Deno.env.get("VAPID_PUBLIC_KEY");
  const vapidOzel = Deno.env.get("VAPID_PRIVATE_KEY");
  const konu = Deno.env.get("VAPID_KONU");
  if (!url || !anahtar || !vapidGenel || !vapidOzel || !konu) {
    return Response.json({ hata: "VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY ya da VAPID_KONU eksik." }, { status: 500 });
  }
  webpush.setVapidDetails(konu, vapidGenel, vapidOzel);
  const db = createClient(url, anahtar, { auth: { persistSession: false } });

  const simdi = new Date();
  // Önce "gönderildi" işaretlenir (aynı bildirim iki kez gitmesin), sonra gönderilir.
  const { data: bekleyen, error } = await db
    .from("bildirim_kuyrugu")
    .update({ gonderildi: true })
    .eq("gonderildi", false)
    .lte("zaman", simdi.toISOString())
    .select("user_id, anahtar, zaman, baslik, govde");
  if (error) return Response.json({ hata: error.message }, { status: 500 });

  let gonderilen = 0, atlanan = 0, silinenAbonelik = 0;
  const taze = (bekleyen ?? []).filter((b) => simdi.getTime() - new Date(b.zaman).getTime() <= COK_GEC_MS);
  atlanan += (bekleyen ?? []).length - taze.length;

  if (taze.length > 0) {
    const kullanicilar = [...new Set(taze.map((b) => b.user_id))];
    const { data: abonelikler } = await db
      .from("push_abonelikleri")
      .select("id, user_id, endpoint, p256dh, auth")
      .in("user_id", kullanicilar);
    const cihazlar = new Map<string, NonNullable<typeof abonelikler>>();
    for (const a of abonelikler ?? []) {
      if (!cihazlar.has(a.user_id)) cihazlar.set(a.user_id, []);
      cihazlar.get(a.user_id)!.push(a);
    }
    const olu: string[] = [];
    await Promise.all(taze.flatMap((b) =>
      (cihazlar.get(b.user_id) ?? []).map(async (a) => {
        if (!izinliMi(a.endpoint)) { olu.push(a.id); return; }
        try {
          await webpush.sendNotification(
            { endpoint: a.endpoint, keys: { p256dh: a.p256dh, auth: a.auth } },
            JSON.stringify({ baslik: b.baslik, govde: b.govde, anahtar: b.anahtar }),
            { TTL: 3600, urgency: "high" },
          );
          gonderilen++;
        } catch (e) {
          const kod = (e as { statusCode?: number }).statusCode;
          if (kod === 404 || kod === 410) olu.push(a.id); // abonelik artık geçerli değil
          else console.error("Gönderilemedi", kod, (e as Error).message);
        }
      })
    ));
    if (olu.length > 0) {
      await db.from("push_abonelikleri").delete().in("id", olu);
      silinenAbonelik = olu.length;
    }
  }

  // Eski gönderilmiş kayıtları temizle.
  await db.from("bildirim_kuyrugu").delete().eq("gonderildi", true)
    .lt("zaman", new Date(simdi.getTime() - TEMIZLIK_MS).toISOString());

  return Response.json({ gonderilen, atlanan, silinenAbonelik });
});
