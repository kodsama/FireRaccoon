import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    
    self.minSize = NSSize(width: 900, height: 700)
    self.setContentSize(NSSize(width: 1200, height: 800))

    RegisterGeneratedPlugins(registry: flutterViewController)

    FlutterMethodChannel(
      name: "fireraccoon/region",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    ).setMethodCallHandler { call, result in
      if call.method == "region" {
        result(Locale.current.regionCode)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }
}
