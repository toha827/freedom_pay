import 'package:flutter_test/flutter_test.dart';
import 'package:freedom_pay/freedom_pay.dart';
import 'package:freedom_pay/freedom_pay_platform_interface.dart';
import 'package:freedom_pay/freedom_pay_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFreedomPayPlatform
    with MockPlatformInterfaceMixin
    implements FreedomPayPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final FreedomPayPlatform initialPlatform = FreedomPayPlatform.instance;

  test('$MethodChannelFreedomPay is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFreedomPay>());
  });

  test('getPlatformVersion', () async {
    FreedomPay freedomPayPlugin = FreedomPay();
    MockFreedomPayPlatform fakePlatform = MockFreedomPayPlatform();
    FreedomPayPlatform.instance = fakePlatform;

    expect(await freedomPayPlugin.getPlatformVersion(), '42');
  });
}
