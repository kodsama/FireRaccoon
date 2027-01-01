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

    FlutterMethodChannel(
      name: "fireraccoon/clipboard",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    ).setMethodCallHandler { call, result in
      guard call.method == "copySecret",
        let arguments = call.arguments as? [String: Any],
        let text = arguments["text"] as? String,
        let seconds = arguments["seconds"] as? Int
      else { return result(FlutterMethodNotImplemented) }
      let pasteboard = NSPasteboard.general
      pasteboard.clearContents()
      pasteboard.setString(text, forType: .string)
      // Asks clipboard histories not to keep it: http://nspasteboard.org
      pasteboard.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType"))
      let copied = pasteboard.changeCount
      DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(seconds)) {
        if pasteboard.changeCount == copied { pasteboard.clearContents() }
      }
      result(nil)
    }

    super.awakeFromNib()
  }
}
