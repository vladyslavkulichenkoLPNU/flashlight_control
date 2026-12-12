import Flutter
import UIKit

public class FlashlightControlPlugin: NSObject, FlutterPlugin, FlashlightControlPluginApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = FlashlightControlPlugin()
    FlashlightControlPluginApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  public func getPlatformVersion() throws -> String {
    return "iOS " + UIDevice.current.systemVersion
  }
}
