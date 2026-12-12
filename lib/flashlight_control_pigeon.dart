import 'package:flutter/foundation.dart';

import 'flashlight_control_platform_interface.dart';
import 'src/messages.g.dart';

/// An implementation of [FlashlightControlPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonFlashlightControl extends FlashlightControlPlatform {
  /// Creates a new plugin implementation instance.
  PigeonFlashlightControl({@visibleForTesting FlashlightControlPluginApi? api})
    : _hostApi = api ?? FlashlightControlPluginApi();

  final FlashlightControlPluginApi _hostApi;

  @override
  Future<String?> getPlatformVersion() async {
    return _hostApi.getPlatformVersion();
  }
}
