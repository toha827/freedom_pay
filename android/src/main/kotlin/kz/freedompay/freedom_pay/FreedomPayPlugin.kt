package kz.freedompay.freedom_pay

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry

class FreedomPayPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware,
    PluginRegistry.ActivityResultListener {

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    
    private var merchantId: String = ""
    private var secretKey: String = ""
    private var region: String = "KZ"
    
    private var pendingResult: Result? = null
    private val REQUEST_CODE_PAYMENT = 8847

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "freedom_pay")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initialize" -> {
                merchantId = call.argument<String>("merchantId") ?: ""
                secretKey = call.argument<String>("secretKey") ?: ""
                region = call.argument<String>("region") ?: "KZ"
                result.success(null)
            }
            "startPayment" -> {
                if (activity == null) {
                    result.error("NO_ACTIVITY", "Freedom Pay requires a foreground activity.", null)
                    return
                }
                if (pendingResult != null) {
                    result.error("ALREADY_ACTIVE", "A payment flow is already in progress.", null)
                    return
                }
                if (merchantId.isEmpty() || secretKey.isEmpty()) {
                    result.error("UNINITIALIZED", "Freedom Pay must be initialized first with merchantId and secretKey.", null)
                    return
                }

                pendingResult = result

                val intent = Intent(activity, FreedomPayActivity::class.java).apply {
                    putExtra("merchantId", merchantId)
                    putExtra("secretKey", secretKey)
                    putExtra("region", region)
                    putExtra("amount", call.argument<Double>("amount") ?: 0.0)
                    putExtra("currency", call.argument<String>("currency") ?: "KZT")
                    putExtra("orderId", call.argument<String>("orderId") ?: "")
                    putExtra("userId", call.argument<String>("userId") ?: "")
                    putExtra("description", call.argument<String>("description") ?: "")
                    putExtra("language", call.argument<String>("language") ?: "ru")
                    putExtra("testingMode", call.argument<Boolean>("testingMode") ?: true)
                    putExtra("autoClearing", call.argument<Boolean>("autoClearing") ?: true)
                    putExtra("userPhone", call.argument<String>("userPhone"))
                    putExtra("userEmail", call.argument<String>("userEmail"))
                    putExtra("userContactEmail", call.argument<String>("userContactEmail"))
                }

                activity?.startActivityForResult(intent, REQUEST_CODE_PAYMENT)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode == REQUEST_CODE_PAYMENT) {
            val result = pendingResult
            pendingResult = null
            
            if (result != null) {
                val response = mutableMapOf<String, Any?>()
                if (data != null) {
                    val status = data.getStringExtra("status") ?: "cancelled"
                    response["status"] = status
                    response["transactionId"] = data.getStringExtra("transactionId")
                    response["error"] = data.getStringExtra("error")
                } else {
                    response["status"] = "cancelled"
                    response["error"] = "No result returned from payment activity."
                }
                result.success(response)
            }
            return true
        }
        return false
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeActivityResultListener(this)
        activity = null
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activity = null
        activityBinding = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
