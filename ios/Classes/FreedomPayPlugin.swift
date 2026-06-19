import Flutter
import UIKit

public class FreedomPayPlugin: NSObject, FlutterPlugin, FreedomPayViewControllerDelegate {
  private var pendingResult: FlutterResult?
  
  private var merchantId: String = ""
  private var secretKey: String = ""
  private var region: String = "KZ"

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "freedom_pay", binaryMessenger: registrar.messenger())
    let instance = FreedomPayPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterError(code: "INVALID_ARGS", message: "Arguments must be a Map", details: nil))
        return
      }
      merchantId = args["merchantId"] as? String ?? ""
      secretKey = args["secretKey"] as? String ?? ""
      region = args["region"] as? String ?? "KZ"
      result(nil)
      
    case "startPayment":
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterError(code: "INVALID_ARGS", message: "Arguments must be a Map", details: nil))
        return
      }
      if merchantId.isEmpty || secretKey.isEmpty {
        result(FlutterError(code: "UNINITIALIZED", message: "Freedom Pay must be initialized first.", details: nil))
        return
      }
      if pendingResult != nil {
        result(FlutterError(code: "ALREADY_ACTIVE", message: "A payment flow is already in progress.", details: nil))
        return
      }
      
      pendingResult = result
      
      var params = args
      params["merchantId"] = merchantId
      params["secretKey"] = secretKey
      params["region"] = region
      
      DispatchQueue.main.async {
        self.launchPaymentViewController(params: params)
      }
      
    default:
      result(FlutterMethodNotImplemented)
    }
  }
  
  private var keyWindow: UIWindow? {
    if #available(iOS 13.0, *) {
      return UIApplication.shared.connectedScenes
        .filter { $0.activationState == .foregroundActive }
        .first(where: { $0 is UIWindowScene })
        .flatMap { $0 as? UIWindowScene }?
        .windows
        .first(where: \.isKeyWindow)
    } else {
      return UIApplication.shared.keyWindow
    }
  }

  private func launchPaymentViewController(params: [String: Any]) {
    guard let rootViewController = keyWindow?.rootViewController else {
      pendingResult?(FlutterError(code: "NO_VIEW_CONTROLLER", message: "Could not find root view controller.", details: nil))
      pendingResult = nil
      return
    }
    
    let paymentVC = FreedomPayViewController(params: params)
    paymentVC.delegate = self
    paymentVC.modalPresentationStyle = .fullScreen
    
    rootViewController.present(paymentVC, animated: true, completion: nil)
  }
  
  func paymentDidFinish(status: String, transactionId: String?, error: String?) {
    let result = pendingResult
    pendingResult = nil
    
    if let result = result {
      var response: [String: Any?] = [:]
      response["status"] = status
      response["transactionId"] = transactionId
      response["error"] = error
      result(response)
    }
  }
}
