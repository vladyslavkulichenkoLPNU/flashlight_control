
import 'flashlight_control_platform_interface.dart';

class FlashlightControl {
  Future<String?> getPlatformVersion() {
    return FlashlightControlPlatform.instance.getPlatformVersion();
  }
}
