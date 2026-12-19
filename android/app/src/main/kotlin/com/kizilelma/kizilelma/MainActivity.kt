package com.kizilelma.kizilelma

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Platform kanalı "kizilelma/platform":
 *  - sonEkranKapanma: ekranın son kapandığı an (ACTION_SCREEN_OFF). Odak
 *    sırasında ekranı kilitlemek "odaktan çıkış" sayılmasın diye.
 *  - ekranSuresiIzni / ekranSuresiAyarAc / bugunEkranSuresiDk: kişinin kendi
 *    ekran süresi (UsageStatsManager). Sadece kişinin kendisine gösterilir.
 *  - widgetGuncelle: ana ekran widget'ının verisi (OdakWidget).
 */
class MainActivity : FlutterActivity() {
    private var sonEkranKapanma: Long = 0L
    private var aliciKayitli = false

    private val ekranAlici = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_SCREEN_OFF) {
                sonEkranKapanma = System.currentTimeMillis()
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (!aliciKayitli) {
            val filtre = IntentFilter(Intent.ACTION_SCREEN_OFF)
            if (Build.VERSION.SDK_INT >= 33) {
                registerReceiver(ekranAlici, filtre, Context.RECEIVER_NOT_EXPORTED)
            } else {
                registerReceiver(ekranAlici, filtre)
            }
            aliciKayitli = true
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kizilelma/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sonEkranKapanma" -> result.success(sonEkranKapanma)
                    "ekranSuresiIzni" -> result.success(kullanimIzniVar())
                    "ekranSuresiAyarAc" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        } catch (_: Exception) {
                        }
                        result.success(null)
                    }
                    "widgetGuncelle" -> {
                        OdakWidget.veriYaz(this, call.arguments as? Map<*, *>)
                        result.success(null)
                    }
                    "bugunEkranSuresiDk" -> {
                        val bas = call.argument<Number>("baslangic")?.toLong() ?: 0L
                        result.success(ekranSuresiDk(bas))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        if (aliciKayitli) {
            try {
                unregisterReceiver(ekranAlici)
            } catch (_: Exception) {
            }
            aliciKayitli = false
        }
        super.onDestroy()
    }

    private fun kullanimIzniVar(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mod = if (Build.VERSION.SDK_INT >= 29) {
            ops.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName
            )
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName
            )
        }
        return mod == AppOpsManager.MODE_ALLOWED
    }

    /** Başlangıçtan şimdiye, ana ekran (launcher) hariç ön planda geçen süre. */
    private fun ekranSuresiDk(baslangic: Long): Int? {
        if (!kullanimIzniVar()) return null
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val simdi = System.currentTimeMillis()
        val anaEkran = packageManager.resolveActivity(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),
            PackageManager.MATCH_DEFAULT_ONLY
        )?.activityInfo?.packageName
        val olaylar = usm.queryEvents(baslangic, simdi)
        val olay = UsageEvents.Event()
        val acik = HashMap<String, Long>()
        var toplam = 0L
        while (olaylar.hasNextEvent()) {
            olaylar.getNextEvent(olay)
            if (olay.packageName == anaEkran) continue
            val anahtar = olay.packageName + "/" + olay.className
            when (olay.eventType) {
                1 -> acik[anahtar] = olay.timeStamp // ön plana geldi
                2 -> { // arka plana geçti
                    val bas = acik.remove(anahtar)
                    if (bas != null) toplam += olay.timeStamp - bas
                }
            }
        }
        for ((_, bas) in acik) toplam += simdi - bas
        return (toplam / 60000L).toInt()
    }
}
