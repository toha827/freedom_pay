import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'freedom_pay_method_channel.dart';
import 'freedom_pay.dart';

abstract class FreedomPayPlatform extends PlatformInterface {
  /// Constructs a FreedomPayPlatform.
  FreedomPayPlatform() : super(token: _token);

  static final Object _token = Object();

  static FreedomPayPlatform _instance = MethodChannelFreedomPay();

  /// The default instance of [FreedomPayPlatform] to use.
  ///
  /// Defaults to [MethodChannelFreedomPay].
  static FreedomPayPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FreedomPayPlatform] when
  /// they register themselves.
  static set instance(FreedomPayPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Initializes the native SDK with merchant credentials.
  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    required FreedomPayRegion region,
  }) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  /// Starts the native payment flow.
  Future<FreedomPayResult> startPayment({
    required FreedomPayPaymentRequest request,
  }) {
    throw UnimplementedError('startPayment() has not been implemented.');
  }
}
