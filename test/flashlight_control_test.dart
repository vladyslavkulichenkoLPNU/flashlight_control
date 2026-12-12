import 'package:flutter_test/flutter_test.dart';
import 'package:flashlight_control/flashlight_control.dart';
import 'package:flashlight_control/flashlight_control_pigeon.dart';
import 'package:flashlight_control/flashlight_control_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlashlightControlPlatform
    with MockPlatformInterfaceMixin
    implements FlashlightControlPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final initialPlatform = FlashlightControlPlatform.instance;

  test('PigeonFlashlightControl is the default instance', () {
    expect(initialPlatform, isInstanceOf<PigeonFlashlightControl>());
  });

  test('getPlatformVersion', () async {
    FlashlightControl flashlightControlPlugin = FlashlightControl();
    MockFlashlightControlPlatform fakePlatform = MockFlashlightControlPlatform();
    FlashlightControlPlatform.instance = fakePlatform;

    expect(await flashlightControlPlugin.getPlatformVersion(), '42');
  });
}
