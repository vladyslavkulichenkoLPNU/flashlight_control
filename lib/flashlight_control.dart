import 'package:flashlight_control/flashlight_control_platform_interface.dart';

export 'package:flashlight_control/flashlight_control_platform_interface.dart';
export 'package:flashlight_control/src/flashlight_exception.dart';

abstract final class FlashlightControl {
  static Future<bool> toggle() {
    return FlashlightControlPlatform.instance.toggle();
  }

  static Future<void> turnOff() {
    return FlashlightControlPlatform.instance.turnOff();
  }
}
