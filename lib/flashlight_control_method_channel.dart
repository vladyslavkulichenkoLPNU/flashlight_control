import 'package:flashlight_control/flashlight_control_platform_interface.dart';
import 'package:flashlight_control/src/flashlight_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class MethodChannelFlashlightControl extends FlashlightControlPlatform {
  @visibleForTesting
  final MethodChannel methodChannel = const MethodChannel('flashlight_control');

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> toggle() async {
    if (!_isAndroid) {
      throw const FlashlightUnsupportedPlatformException();
    }

    try {
      final isOn = await methodChannel.invokeMethod<bool>('toggle');
      if (isOn == null) {
        throw const FlashlightException(
          code: 'INVALID_RESPONSE',
          message: 'Native flashlight toggle returned a null state.',
        );
      }
      return isOn;
    } on PlatformException catch (error) {
      throw _mapPlatformException(error);
    } on MissingPluginException {
      throw const FlashlightUnsupportedPlatformException();
    }
  }

  @override
  Future<void> turnOff() async {
    if (!_isAndroid) {
      return;
    }

    try {
      await methodChannel.invokeMethod<bool>('turnOff');
    } on MissingPluginException {
      // Do nothing
    } on PlatformException catch (error) {
      throw _mapPlatformException(error);
    }
  }

  FlashlightException _mapPlatformException(PlatformException error) {
    final message = error.message;
    switch (error.code) {
      case 'UNSUPPORTED_PLATFORM':
        return message != null && message.isNotEmpty
            ? FlashlightUnsupportedPlatformException(message)
            : const FlashlightUnsupportedPlatformException();
      case 'NO_FLASH_HARDWARE':
        return message != null && message.isNotEmpty
            ? FlashlightHardwareUnavailableException(message)
            : const FlashlightHardwareUnavailableException();
      default:
        return FlashlightException(
          code: error.code,
          message: message ?? 'Failed to control the device flashlight.',
        );
    }
  }
}
