import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Cihazın son kilitlendiği an (ms). Odak sırasında kilitlemek çıkış sayılmaz.
  private var sonKilit: Int64 = 0

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Kilit algılama: cihaz kilitlenince korumalı veriler erişilemez olur.
    NotificationCenter.default.addObserver(
      forName: UIApplication.protectedDataWillBecomeUnavailableNotification,
      object: nil, queue: .main
    ) { [weak self] _ in
      self?.sonKilit = Int64(Date().timeIntervalSince1970 * 1000)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let kayit = engineBridge.pluginRegistry.registrar(forPlugin: "KizilelmaPlatform") {
      let kanal = FlutterMethodChannel(name: "kizilelma/platform",
                                       binaryMessenger: kayit.messenger())
      kanal.setMethodCallHandler { [weak self] cagri, sonuc in
        switch cagri.method {
        case "sonEkranKapanma":
          sonuc(self?.sonKilit ?? 0)
        default:
          // Ekran süresi iPhone'da kullanılmaz (Screen Time yok).
          sonuc(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
