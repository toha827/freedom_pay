import 'package:flutter/services.dart';

import 'freedom_pay_platform_interface.dart';
import 'freedom_pay.dart';

/// An implementation of [FreedomPayPlatform] that uses method channels.
class MethodChannelFreedomPay extends FreedomPayPlatform {
  /// The method channel used to interact with the native platform.
  final methodChannel = const MethodChannel('freedom_pay');

  @override
  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    required FreedomPayRegion region,
  }) async {
    await methodChannel.invokeMethod<void>('initialize', {
      'merchantId': merchantId,
      'secretKey': secretKey,
      'region': region.toNativeString(),
    });
  }

  @override
  Future<FreedomPayResult> startPayment({
    required FreedomPayPaymentRequest request,
  }) async {
    final result = await methodChannel.invokeMethod<Map>('startPayment', request.toMap());
    if (result == null) {
      return const FreedomPayResult(
        status: FreedomPayResultStatus.cancelled,
        error: 'Payment was cancelled or returned no result.',
      );
    }
    return FreedomPayResult.fromMap(result);
  }
}
