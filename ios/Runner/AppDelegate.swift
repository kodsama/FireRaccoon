import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "FireRaccoonRegion") {
      FlutterMethodChannel(
        name: "fireraccoon/region",
        binaryMessenger: registrar.messenger()
      ).setMethodCallHandler { call, result in
        if call.method == "region" {
          result(Locale.current.regionCode)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "FireRaccoonClipboard") {
      FlutterMethodChannel(
        name: "fireraccoon/clipboard",
        binaryMessenger: registrar.messenger()
      ).setMethodCallHandler { call, result in
        guard call.method == "copySecret",
          let arguments = call.arguments as? [String: Any],
          let text = arguments["text"] as? String,
          let seconds = arguments["seconds"] as? Int
        else { return result(FlutterMethodNotImplemented) }
        UIPasteboard.general.setItems(
          [["public.utf8-plain-text": text]],
          options: [.expirationDate: Date().addingTimeInterval(TimeInterval(seconds))])
        result(nil)
      }
    }
  }
}
