class FlashlightException implements Exception {
  final String code;
  final String message;

  const FlashlightException({required this.code, required this.message});

  @override
  String toString() => 'FlashlightException($code): $message';
}

class FlashlightUnsupportedPlatformException extends FlashlightException {
  const FlashlightUnsupportedPlatformException([
    String message =
        'Hardware flashlight control is only supported on Android devices.',
  ]) : super(code: 'UNSUPPORTED_PLATFORM', message: message);
}

class FlashlightHardwareUnavailableException extends FlashlightException {
  const FlashlightHardwareUnavailableException([
    String message = 'This device does not have an available camera flash.',
  ]) : super(code: 'NO_FLASH_HARDWARE', message: message);
}
