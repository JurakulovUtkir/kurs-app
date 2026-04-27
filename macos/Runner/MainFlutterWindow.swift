import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Mobile-style window for the admin demo on macOS.
    let preferredSize = NSSize(width: 420, height: 900)
    self.setContentSize(preferredSize)
    self.minSize = NSSize(width: 380, height: 640)
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
