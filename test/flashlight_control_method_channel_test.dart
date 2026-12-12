import 'package:flashlight_control/flashlight_control.dart';
import 'package:flashlight_control/flashlight_control_method_channel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelFlashlightControl platform;
  late List<MethodCall> recordedCalls;

  setUp(() {
    platform = MethodChannelFlashlightControl();
    recordedCalls = <MethodCall>[];
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.methodChannel, null);
  });

  void setChannelHandler(
    Future<Object?>? Function(MethodCall methodCall) handler,
  ) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platform.methodChannel, (call) async {
          recordedCalls.add(call);
          return handler(call);
        });
  }

  group('MethodChannelFlashlightControl on Android', () {
    test('toggle invokes native channel and returns new torch state', () async {
      var torchOn = false;
      setChannelHandler((call) async {
        if (call.method == 'toggle') {
          torchOn = !torchOn;
          return torchOn;
        }
        return null;
      });

      expect(await platform.toggle(), isTrue);
      expect(await platform.toggle(), isFalse);
      expect(recordedCalls.map((c) => c.method).toList(), ['toggle', 'toggle']);
    });

    test('turnOff invokes native turnOff method', () async {
      setChannelHandler((call) async => false);

      await platform.turnOff();

      expect(recordedCalls.map((c) => c.method).toList(), ['turnOff']);
    });

    test('maps NO_FLASH_HARDWARE to '
        'FlashlightHardwareUnavailableException', () async {
      setChannelHandler((call) async {
        throw PlatformException(
          code: 'NO_FLASH_HARDWARE',
          message: 'No flash unit found.',
        );
      });

      await expectLater(
        platform.toggle(),
        throwsA(
          isA<FlashlightHardwareUnavailableException>().having(
            (e) => e.message,
            'message',
            'No flash unit found.',
          ),
        ),
      );
    });

    test('maps UNSUPPORTED_PLATFORM to '
        'FlashlightUnsupportedPlatformException', () async {
      setChannelHandler((call) async {
        throw PlatformException(
          code: 'UNSUPPORTED_PLATFORM',
          message: 'Android only.',
        );
      });

      await expectLater(
        platform.toggle(),
        throwsA(isA<FlashlightUnsupportedPlatformException>()),
      );
    });

    test('maps other PlatformException codes to FlashlightException', () async {
      setChannelHandler((call) async {
        throw PlatformException(
          code: 'CAMERA_ACCESS_ERROR',
          message: 'Camera busy.',
        );
      });

      await expectLater(
        platform.toggle(),
        throwsA(
          isA<FlashlightException>()
              .having((e) => e.code, 'code', 'CAMERA_ACCESS_ERROR')
              .having((e) => e.message, 'message', 'Camera busy.'),
        ),
      );
    });

    test('maps MissingPluginException to '
        'FlashlightUnsupportedPlatformException', () async {
      await expectLater(
        platform.toggle(),
        throwsA(isA<FlashlightUnsupportedPlatformException>()),
      );
    });
  });

  group('MethodChannelFlashlightControl on non-Android platforms', () {
    for (final target in [
      TargetPlatform.iOS,
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.linux,
    ]) {
      test(
        'toggle throws unsupported on $target without channel call',
        () async {
          debugDefaultTargetPlatformOverride = target;
          setChannelHandler((call) async => true);

          await expectLater(
            platform.toggle(),
            throwsA(isA<FlashlightUnsupportedPlatformException>()),
          );
          expect(recordedCalls, isEmpty);
        },
      );

      test('turnOff is a safe no-op on $target without channel call', () async {
        debugDefaultTargetPlatformOverride = target;
        setChannelHandler((call) async => false);

        await platform.turnOff();

        expect(recordedCalls, isEmpty);
      });
    }
  });
}
