import Flutter
import UIKit

public class FlashlightControlPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "flashlight_control",
      binaryMessenger: registrar.messenger()
    )
    let instance = FlashlightControlPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(
      FlutterError(
        code: "UNSUPPORTED_PLATFORM",
        message: "Hardware flashlight control is only supported on Android.",
        details: nil
      )
    )
  }
}
