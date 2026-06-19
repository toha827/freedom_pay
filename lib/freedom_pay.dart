import 'freedom_pay_platform_interface.dart';

enum FreedomPayRegion {
  kz,
  uz,
  kg;

  String toNativeString() {
    switch (this) {
      case FreedomPayRegion.kz:
        return 'KZ';
      case FreedomPayRegion.uz:
        return 'UZ';
      case FreedomPayRegion.kg:
        return 'KG';
    }
  }
}

enum FreedomPayLanguage {
  ru,
  kk,
  en;

  String toNativeString() {
    switch (this) {
      case FreedomPayLanguage.ru:
        return 'ru';
      case FreedomPayLanguage.kk:
        return 'kk';
      case FreedomPayLanguage.en:
        return 'en';
    }
  }
}

enum FreedomPayResultStatus {
  success,
  failed,
  cancelled,
}

class FreedomPayPaymentRequest {
  final double amount;
  final String currency;
  final String orderId;
  final String userId;
  final String description;
  final FreedomPayLanguage language;
  final bool testingMode;
  final bool autoClearing;
  final String? userPhone;
  final String? userEmail;
  final String? userContactEmail;

  const FreedomPayPaymentRequest({
    required this.amount,
    required this.currency,
    required this.orderId,
    required this.userId,
    required this.description,
    this.language = FreedomPayLanguage.ru,
    this.testingMode = true,
    this.autoClearing = true,
    this.userPhone,
    this.userEmail,
    this.userContactEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'currency': currency,
      'orderId': orderId,
      'userId': userId,
      'description': description,
      'language': language.toNativeString(),
      'testingMode': testingMode,
      'autoClearing': autoClearing,
      'userPhone': userPhone,
      'userEmail': userEmail,
      'userContactEmail': userContactEmail,
    };
  }
}

class FreedomPayResult {
  final FreedomPayResultStatus status;
  final String? transactionId;
  final String? error;

  const FreedomPayResult({
    required this.status,
    this.transactionId,
    this.error,
  });

  factory FreedomPayResult.fromMap(Map<dynamic, dynamic> map) {
    final statusStr = map['status'] as String?;
    FreedomPayResultStatus status;
    if (statusStr == 'success') {
      status = FreedomPayResultStatus.success;
    } else if (statusStr == 'failed') {
      status = FreedomPayResultStatus.failed;
    } else {
      status = FreedomPayResultStatus.cancelled;
    }

    return FreedomPayResult(
      status: status,
      transactionId: map['transactionId'] as String?,
      error: map['error'] as String?,
    );
  }

  @override
  String toString() {
    return 'FreedomPayResult(status: $status, transactionId: $transactionId, error: $error)';
  }
}

class FreedomPay {
  const FreedomPay();

  /// Initializes the Freedom Pay SDK with merchant credentials.
  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    FreedomPayRegion region = FreedomPayRegion.kz,
  }) {
    return FreedomPayPlatform.instance.initialize(
      merchantId: merchantId,
      secretKey: secretKey,
      region: region,
    );
  }

  /// Starts the payment page flow by launching a native full-screen view.
  Future<FreedomPayResult> startPayment({
    required FreedomPayPaymentRequest request,
  }) {
    return FreedomPayPlatform.instance.startPayment(request: request);
  }
}
