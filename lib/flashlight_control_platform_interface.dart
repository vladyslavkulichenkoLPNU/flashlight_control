import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flashlight_control_pigeon.dart';

abstract class FlashlightControlPlatform extends PlatformInterface {
  /// Constructs a FlashlightControlPlatform.
  FlashlightControlPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlashlightControlPlatform _instance = PigeonFlashlightControl();

  /// The instance of [FlashlightControlPlatform] to use.
  ///
  /// Defaults to [PigeonFlashlightControl].
  static FlashlightControlPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlashlightControlPlatform] when
  /// they register themselves.
  static set instance(FlashlightControlPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
