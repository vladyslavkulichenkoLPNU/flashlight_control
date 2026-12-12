import 'package:flashlight_control/flashlight_control.dart';
import 'package:flashlight_control/flashlight_control_method_channel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakeFlashlightControlPlatform
    with MockPlatformInterfaceMixin
    implements FlashlightControlPlatform {
  bool isOn = false;
  int turnOffCalls = 0;

  @override
  Future<bool> toggle() async {
    isOn = !isOn;
    return isOn;
  }

  @override
  Future<void> turnOff() async {
    turnOffCalls++;
    isOn = false;
  }
}

void main() {
  final initialPlatform = FlashlightControlPlatform.instance;

  tearDown(() {
    FlashlightControlPlatform.instance = initialPlatform;
  });

  test('MethodChannelFlashlightControl is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlashlightControl>());
  });

  test('toggle delegates to FlashlightControlPlatform.instance', () async {
    final fakePlatform = _FakeFlashlightControlPlatform();
    FlashlightControlPlatform.instance = fakePlatform;

    expect(await FlashlightControl.toggle(), isTrue);
    expect(await FlashlightControl.toggle(), isFalse);
  });

  test('turnOff delegates to FlashlightControlPlatform.instance', () async {
    final fakePlatform = _FakeFlashlightControlPlatform()..isOn = true;
    FlashlightControlPlatform.instance = fakePlatform;

    await FlashlightControl.turnOff();

    expect(fakePlatform.turnOffCalls, 1);
    expect(fakePlatform.isOn, isFalse);
  });
}
