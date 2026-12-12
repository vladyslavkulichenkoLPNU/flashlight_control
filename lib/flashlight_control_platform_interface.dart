import 'package:flashlight_control/flashlight_control_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

abstract class FlashlightControlPlatform extends PlatformInterface {
  FlashlightControlPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlashlightControlPlatform _instance = MethodChannelFlashlightControl();

  static FlashlightControlPlatform get instance => _instance;

  static set instance(FlashlightControlPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool> toggle() {
    throw UnimplementedError('toggle() has not been implemented.');
  }

  Future<void> turnOff() {
    throw UnimplementedError('turnOff() has not been implemented.');
  }
}
