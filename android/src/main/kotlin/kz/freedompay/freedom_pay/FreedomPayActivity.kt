package kz.freedompay.freedom_pay

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.view.ViewGroup
import android.widget.FrameLayout
import kz.freedompay.paymentsdk.api.FreedomAPI
import kz.freedompay.paymentsdk.api.model.config.Region
import kz.freedompay.paymentsdk.api.model.Currency
import kz.freedompay.paymentsdk.api.model.FreedomResult
import kz.freedompay.paymentsdk.api.model.PaymentResponse
import kz.freedompay.paymentsdk.api.model.StandardPaymentRequest
import kz.freedompay.paymentsdk.api.model.config.SdkConfiguration
import kz.freedompay.paymentsdk.api.model.config.UserConfiguration
import kz.freedompay.paymentsdk.api.model.config.OperationalConfiguration
import kz.freedompay.paymentsdk.api.model.config.Language
import kz.freedompay.paymentsdk.api.view.PaymentView

class FreedomPayActivity : Activity() {

    private lateinit var paymentView: PaymentView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Initialize PaymentView programmatically
        paymentView = PaymentView(this)
        val params = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        )
        paymentView.layoutParams = params
        setContentView(paymentView)

        val merchantId = intent.getStringExtra("merchantId") ?: ""
        val secretKey = intent.getStringExtra("secretKey") ?: ""
        val regionStr = intent.getStringExtra("region") ?: "KZ"
        
        val amount = intent.getDoubleExtra("amount", 0.0)
        val currencyStr = intent.getStringExtra("currency") ?: "KZT"
        val orderId = intent.getStringExtra("orderId") ?: ""
        val userId = intent.getStringExtra("userId") ?: ""
        val description = intent.getStringExtra("description") ?: ""
        
        val languageStr = intent.getStringExtra("language") ?: "ru"
        val testingMode = intent.getBooleanExtra("testingMode", true)
        val autoClearing = intent.getBooleanExtra("autoClearing", true)
        
        val userPhone = intent.getStringExtra("userPhone")
        val userEmail = intent.getStringExtra("userEmail")
        val userContactEmail = intent.getStringExtra("userContactEmail")

        val region = try {
            Region.valueOf(regionStr.uppercase())
        } catch (e: Exception) {
            Region.KZ
        }

        val currency = try {
            Currency.valueOf(currencyStr.uppercase())
        } catch (e: Exception) {
            Currency.KZT
        }

        val sdkLanguage = try {
            Language.valueOf(languageStr.uppercase())
        } catch (e: Exception) {
            Language.RU
        }

        val freedomApi = FreedomAPI.create(merchantId, secretKey, region)
        freedomApi.setPaymentView(paymentView)

        val userConfig = UserConfiguration(
            userPhone = userPhone,
            userContactEmail = userContactEmail,
            userEmail = userEmail
        )
        val operationalConfig = OperationalConfiguration(
            testingMode = testingMode,
            language = sdkLanguage,
            autoClearing = autoClearing
        )
        val config = SdkConfiguration(
            userConfiguration = userConfig,
            operationalConfiguration = operationalConfig
        )
        freedomApi.setConfiguration(config)

        val paymentRequest = StandardPaymentRequest(
            amount = amount.toFloat(),
            currency = currency,
            description = description,
            userId = userId,
            orderId = orderId
        )

        freedomApi.createPaymentPage(paymentRequest = paymentRequest) { result ->
            val returnIntent = Intent()
            when (result) {
                is FreedomResult.Success -> {
                    returnIntent.putExtra("status", "success")
                    val paymentId = result.value.paymentId
                    returnIntent.putExtra("transactionId", paymentId.toString())
                    setResult(RESULT_OK, returnIntent)
                    finish()
                }
                is FreedomResult.Error -> {
                    returnIntent.putExtra("status", "failed")
                    val errorMessage = when(result) {
                        is FreedomResult.Error.Transaction -> "Transaction error (${result.errorCode}): ${result.errorDescription}"
                        is FreedomResult.Error.ValidationError -> "Validation error: ${result.errors.joinToString()}"
                        else -> result.toString()
                    }
                    returnIntent.putExtra("error", errorMessage)
                    setResult(RESULT_OK, returnIntent)
                    finish()
                }
            }
        }
    }

    override fun onBackPressed() {
        val returnIntent = Intent()
        returnIntent.putExtra("status", "cancelled")
        returnIntent.putExtra("error", "Payment cancelled by user")
        setResult(RESULT_CANCELED, returnIntent)
        super.onBackPressed()
    }
}
