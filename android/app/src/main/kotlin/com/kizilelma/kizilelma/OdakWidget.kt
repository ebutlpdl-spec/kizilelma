package com.kizilelma.kizilelma

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

/**
 * Ana ekran widget'ı.
 *  - Odak ya da mola sürerken: geri sayım. Sayaç telefonun kendisinde işler,
 *    uygulama kapalıyken de akar. Bitiş anında alarmla yenilenir.
 *  - Boştayken: bugünkü ölçülen süre, günlük hedef, çalışma serisi ve
 *    YKS'ye kalan gün.
 * Veriyi uygulama "widgetGuncelle" kanalıyla yazar (veriYaz).
 */
class OdakWidget : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        hepsiniCiz(context, appWidgetManager, appWidgetIds)
    }

    override fun onDisabled(context: Context) {
        alarmKur(context, 0L)
    }

    companion object {
        private const val TERCIH = "kizilelma_widget"
        private val istanbul: TimeZone = TimeZone.getTimeZone("Europe/Istanbul")

        /** Uygulamadan gelen veriyi saklar ve widget'ları yeniden çizer. */
        fun veriYaz(context: Context, veri: Map<*, *>?) {
            if (veri == null) return
            val e = context.getSharedPreferences(TERCIH, Context.MODE_PRIVATE).edit()
            for ((k, v) in veri) {
                val anahtar = k as? String ?: continue
                when (v) {
                    is String -> e.putString(anahtar, v)
                    is Boolean -> e.putBoolean(anahtar, v)
                    is Number -> e.putLong(anahtar, v.toLong())
                    null -> e.remove(anahtar)
                }
            }
            e.apply()
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, OdakWidget::class.java))
            hepsiniCiz(context, mgr, ids)
        }

        private fun hepsiniCiz(context: Context, mgr: AppWidgetManager, ids: IntArray) {
            if (ids.isEmpty()) {
                alarmKur(context, 0L)
                return
            }
            var sonrakiYenileme = 0L
            for (id in ids) {
                val (gorunum, yenileme) = ciz(context)
                mgr.updateAppWidget(id, gorunum)
                sonrakiYenileme = yenileme
            }
            alarmKur(context, sonrakiYenileme)
        }

        /** Widget'ın görünümü ve bir sonraki yenileme anı (yoksa 0). */
        private fun ciz(context: Context): Pair<RemoteViews, Long> {
            val p = context.getSharedPreferences(TERCIH, Context.MODE_PRIVATE)
            val v = RemoteViews(context.packageName, R.layout.widget_odak)
            val simdi = System.currentTimeMillis()
            val bugun = gunAnahtari(simdi)

            var durum = p.getString("durum", "bos") ?: "bos"
            val bitis = p.getLong("bitisMs", 0L)
            val molaBitis = p.getLong("molaBitisMs", 0L)
            val ders = p.getString("ders", "") ?: ""
            var odakBitti = false
            // Uygulama kapalıyken süre dolduysa durumu burada ilerlet.
            if (durum == "odak" && simdi >= bitis) {
                odakBitti = true
                durum = if (simdi < molaBitis) "mola" else "bos"
            }
            if (durum == "mola" && simdi >= molaBitis) durum = "bos"

            var yenileme = 0L
            when (durum) {
                "odak" -> {
                    v.setTextViewText(R.id.ust, if (ders.isEmpty()) "Odak" else "$ders · odak")
                    sayaciGoster(v, bitis - simdi)
                    v.setTextViewText(R.id.alt, "kalan süre")
                    v.setViewVisibility(R.id.seri, View.GONE)
                    yenileme = bitis
                }
                "mola" -> {
                    v.setTextViewText(R.id.ust, if (odakBitti) "Odak bitti · mola" else "Mola")
                    sayaciGoster(v, molaBitis - simdi)
                    v.setTextViewText(R.id.alt, "mola bitince yeni seans")
                    v.setViewVisibility(R.id.seri, View.GONE)
                    yenileme = molaBitis
                }
                "serbest" -> {
                    // Serbest seans: telefon sayacı ileri sayar, bitişi yok.
                    v.setTextViewText(R.id.ust, if (ders.isEmpty()) "Serbest odak" else "$ders · serbest")
                    val bas = p.getLong("serbestBaslangicMs", simdi)
                    v.setViewVisibility(R.id.buyuk, View.GONE)
                    v.setViewVisibility(R.id.sayac, View.VISIBLE)
                    v.setChronometer(
                        R.id.sayac,
                        SystemClock.elapsedRealtime() - maxOf(0L, simdi - bas),
                        null,
                        true
                    )
                    if (Build.VERSION.SDK_INT >= 24) {
                        v.setChronometerCountDown(R.id.sayac, false)
                    }
                    v.setTextViewText(R.id.alt, "geçen süre")
                    v.setViewVisibility(R.id.seri, View.GONE)
                }
                "serbest_duraklatildi" -> {
                    v.setTextViewText(R.id.ust, "Serbest odak duraklatıldı")
                    sayaciGizle(v)
                    v.setTextViewText(R.id.buyuk, dakikaSaniye(p.getLong("gecenSn", 0L)))
                    v.setTextViewText(R.id.alt, "devam etmek için dokun")
                    v.setViewVisibility(R.id.seri, View.GONE)
                }
                "duraklatildi" -> {
                    v.setTextViewText(R.id.ust, "Odak duraklatıldı")
                    sayaciGizle(v)
                    v.setTextViewText(R.id.buyuk, dakikaSaniye(p.getLong("kalanSn", 0L)))
                    v.setTextViewText(R.id.alt, "devam etmek için dokun")
                    v.setViewVisibility(R.id.seri, View.GONE)
                }
                else -> {
                    val ayniGun = p.getString("gun", "") == bugun
                    // Seans uygulama kapalıyken bittiyse onun süresi de eklenir.
                    val sonDurum = p.getString("durum", "bos")
                    val dk = when {
                        !ayniGun -> 0L
                        sonDurum == "odak" || sonDurum == "mola" -> p.getLong("bitinceDk", 0L)
                        else -> p.getLong("bugunDk", 0L)
                    }
                    val hedef = p.getLong("hedefDk", 0L)
                    v.setTextViewText(
                        R.id.ust,
                        if (odakBitti) "Odak bitti · bugün" else "Kızılelma · bugün"
                    )
                    sayaciGizle(v)
                    v.setTextViewText(R.id.buyuk, sureYaz(dk))
                    v.setTextViewText(
                        R.id.alt,
                        if (hedef > 0) "Hedef ${sureYaz(hedef)} · %${dk * 100 / hedef}"
                        else "Günlük hedef yok"
                    )
                    v.setViewVisibility(R.id.seri, View.VISIBLE)
                    v.setTextViewText(R.id.seri, "Seri ${p.getLong("seri", 0L)} gün")
                }
            }
            v.setTextViewText(R.id.yks, yksMetni(p, bugun))

            val ac = Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            v.setOnClickPendingIntent(
                R.id.kok,
                PendingIntent.getActivity(
                    context, 0, ac,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )
            return Pair(v, yenileme)
        }

        private fun sayaciGoster(v: RemoteViews, kalanMs: Long) {
            v.setViewVisibility(R.id.buyuk, View.GONE)
            v.setViewVisibility(R.id.sayac, View.VISIBLE)
            val taban = SystemClock.elapsedRealtime() + maxOf(0L, kalanMs)
            v.setChronometer(R.id.sayac, taban, null, true)
            if (Build.VERSION.SDK_INT >= 24) {
                v.setChronometerCountDown(R.id.sayac, true)
            }
        }

        private fun sayaciGizle(v: RemoteViews) {
            v.setChronometer(R.id.sayac, SystemClock.elapsedRealtime(), null, false)
            v.setViewVisibility(R.id.sayac, View.GONE)
            v.setViewVisibility(R.id.buyuk, View.VISIBLE)
        }

        private fun yksMetni(p: android.content.SharedPreferences, bugun: String): String {
            val yil = p.getLong("yksYil", 0L)
            if (yil == 0L) return ""
            val tarih = p.getString("yksTarih", "") ?: ""
            if (tarih.isEmpty()) return "$yil YKS · tarih bekleniyor"
            val kalan = gunFarki(bugun, tarih)
            val ek = if (p.getBoolean("yksTahmini", false)) " (tahmini)" else ""
            return if (kalan <= 0) "$yil YKS · bugün" else "$yil YKS · $kalan gün$ek"
        }

        /** Odak ya da mola bitince widget'ı yenilemek için alarm (0: iptal). */
        private fun alarmKur(context: Context, an: Long) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val istek = Intent(context, OdakWidget::class.java)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(
                    AppWidgetManager.EXTRA_APPWIDGET_IDS,
                    AppWidgetManager.getInstance(context)
                        .getAppWidgetIds(ComponentName(context, OdakWidget::class.java))
                )
            val pi = PendingIntent.getBroadcast(
                context, 7, istek,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            am.cancel(pi)
            if (an <= System.currentTimeMillis()) return
            try {
                if (Build.VERSION.SDK_INT >= 31 && !am.canScheduleExactAlarms()) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC, an + 1000L, pi)
                } else {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC, an + 1000L, pi)
                }
            } catch (_: SecurityException) {
                am.set(AlarmManager.RTC, an + 1000L, pi)
            }
        }

        private fun gunAnahtari(ms: Long): String {
            val f = SimpleDateFormat("yyyy-MM-dd", Locale.US)
            f.timeZone = istanbul
            return f.format(ms)
        }

        /** İki gün anahtarı arasındaki gün farkı. */
        private fun gunFarki(a: String, b: String): Long {
            val f = SimpleDateFormat("yyyy-MM-dd", Locale.US)
            f.timeZone = TimeZone.getTimeZone("UTC")
            return try {
                val x = f.parse(a)!!.time
                val y = f.parse(b)!!.time
                (y - x) / 86_400_000L
            } catch (_: Exception) {
                0L
            }
        }

        /** "2s 10dk" biçimi (uygulamadaki sureYaz ile aynı). */
        private fun sureYaz(dakika: Long): String {
            if (dakika <= 0) return "0dk"
            val s = dakika / 60
            val d = dakika % 60
            return when {
                s == 0L -> "${d}dk"
                d == 0L -> "${s}s"
                else -> "${s}s ${d}dk"
            }
        }

        private fun dakikaSaniye(sn: Long): String {
            val t = maxOf(0L, sn)
            return String.format(Locale.US, "%02d:%02d", t / 60, t % 60)
        }
    }
}
