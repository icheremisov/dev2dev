package com.devtodev.devtodev

import android.app.Activity
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
// import com.devtodev.analytics.DTDAnalytics
// import com.devtodev.analytics.DTDAnalyticsConfiguration
// import com.devtodev.analytics.DTDLogLevel
// import com.devtodev.analytics.DTDTrackingStatus

// Temporary stubs for build validation without actual SDK
object DTDAnalytics {
    fun initialize(context: Activity, key: String, config: Any) {}
    fun setUserId(userId: String) {}
    fun setCurrentLevel(level: Int) {}
    fun setTrackingAvailability(status: Any) {}
    fun coppaControlEnable() {}
    fun customEvent(name: String, params: Map<String, Any>?) {}
    fun currencyAccrual(name: String, amount: Double, accType: String?, purchaseType: String?) {}
    fun currencyPurchase(type: String, amount: Double, name: String, currencyName: String, currencyAmount: Double) {}
    fun levelUp(level: Int) {}
    fun tutorialBegin(id: String) {}
    fun tutorialComplete(id: String) {}
    fun setUserAttributes(attrs: Map<String, Any>) {}
    fun sendPushToken(token: String) {}
    fun getABTestValue(testName: String, key: String): Any? = null
    fun getABTestValues(testName: String): Map<String, Any> = emptyMap()
    fun getRemoteConfigValue(key: String): Any? = null
    fun getRemoteConfigValues(): Map<String, Any> = emptyMap()
}

class DTDAnalyticsConfiguration {
    var currentLevel: Int? = null
    var userId: String? = null
    var trackingAvailability: Any? = null
    var logLevel: Any? = null
    var applicationVersion: String? = null
}

enum class DTDLogLevel { NO, ERROR, WARNING, INFO, DEBUG }
enum class DTDTrackingStatus { ENABLE, DISABLE }

class DevtodevPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var activity: Activity? = null

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "devtodev")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "initialize" -> initialize(call, result)
            "setUserId" -> setUserId(call, result)
            "setCurrentLevel" -> setCurrentLevel(call, result)
            "setTrackingAvailability" -> setTrackingAvailability(call, result)
            "coppaControlEnable" -> coppaControlEnable(result)
            "customEvent" -> customEvent(call, result)
            "currencyAccrual" -> currencyAccrual(call, result)
            "currencyPurchase" -> currencyPurchase(call, result)
            "levelUp" -> levelUp(call, result)
            "tutorialBegin" -> tutorialBegin(call, result)
            "tutorialComplete" -> tutorialComplete(call, result)
            "setUserAttributes" -> setUserAttributes(call, result)
            "getPushToken" -> getPushToken(result)
            "sendPushToken" -> sendPushToken(call, result)
            "getABTestValue" -> getABTestValue(call, result)
            "getABTestValues" -> getABTestValues(call, result)
            "getRemoteConfigValue" -> getRemoteConfigValue(call, result)
            "getRemoteConfigValues" -> getRemoteConfigValues(result)
            else -> result.notImplemented()
        }
    }

    private fun initialize(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val applicationKey = args?.get("applicationKey") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "applicationKey is required", null)
                return
            }

        val config = DTDAnalyticsConfiguration()
        val configMap = args["configuration"] as? Map<*, *>

        configMap?.let {
            (it["currentLevel"] as? Number)?.toInt()?.let { level ->
                config.currentLevel = level
            }
            (it["userId"] as? String)?.let { userId ->
                config.userId = userId
            }
            (it["trackingAvailability"] as? String)?.let { status ->
                config.trackingAvailability = if (status == "enable") {
                    DTDTrackingStatus.ENABLE
                } else {
                    DTDTrackingStatus.DISABLE
                }
            }
            (it["logLevel"] as? String)?.let { logLevel ->
                config.logLevel = parseLogLevel(logLevel)
            }
            (it["applicationVersion"] as? String)?.let { version ->
                config.applicationVersion = version
            }
        }

        activity?.let {
            DTDAnalytics.initialize(it, applicationKey, config)
            result.success(null)
        } ?: run {
            result.error("NO_ACTIVITY", "Activity is not available", null)
        }
    }

    private fun setUserId(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val userId = args?.get("userId") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "userId is required", null)
                return
            }
        DTDAnalytics.setUserId(userId)
        result.success(null)
    }

    private fun setCurrentLevel(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val level = args?.get("level") as? Number
            ?: run {
                result.error("INVALID_ARGUMENT", "level is required", null)
                return
            }
        DTDAnalytics.setCurrentLevel(level.toInt())
        result.success(null)
    }

    private fun setTrackingAvailability(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val status = args?.get("status") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "status is required", null)
                return
            }
        val trackingStatus = if (status == "enable") {
            DTDTrackingStatus.ENABLE
        } else {
            DTDTrackingStatus.DISABLE
        }
        DTDAnalytics.setTrackingAvailability(trackingStatus)
        result.success(null)
    }

    private fun coppaControlEnable(result: Result) {
        DTDAnalytics.coppaControlEnable()
        result.success(null)
    }

    private fun customEvent(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val eventName = args?.get("eventName") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "eventName is required", null)
                return
            }
        val parameters = args["parameters"] as? Map<*, *>
        DTDAnalytics.customEvent(eventName, parameters as? Map<String, Any>)
        result.success(null)
    }

    private fun currencyAccrual(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val currencyName = args?.get("currencyName") as? String
        val currencyAmount = args?.get("currencyAmount") as? Number
        if (currencyName == null || currencyAmount == null) {
            result.error("INVALID_ARGUMENT", "currencyName and currencyAmount are required", null)
            return
        }
        val accType = args["accType"] as? String
        val purchaseType = args["purchaseType"] as? String
        DTDAnalytics.currencyAccrual(
            currencyName,
            currencyAmount.toDouble(),
            accType,
            purchaseType
        )
        result.success(null)
    }

    private fun currencyPurchase(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val purchaseType = args?.get("purchaseType") as? String
        val purchaseAmount = args?.get("purchaseAmount") as? Number
        val purchaseName = args?.get("purchaseName") as? String
        val currencyName = args?.get("currencyName") as? String
        val currencyAmount = args?.get("currencyAmount") as? Number

        if (purchaseType == null || purchaseAmount == null || purchaseName == null ||
            currencyName == null || currencyAmount == null
        ) {
            result.error("INVALID_ARGUMENT", "All purchase parameters are required", null)
            return
        }

        DTDAnalytics.currencyPurchase(
            purchaseType,
            purchaseAmount.toDouble(),
            purchaseName,
            currencyName,
            currencyAmount.toDouble()
        )
        result.success(null)
    }

    private fun levelUp(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val level = args?.get("level") as? Number
            ?: run {
                result.error("INVALID_ARGUMENT", "level is required", null)
                return
            }
        DTDAnalytics.levelUp(level.toInt())
        result.success(null)
    }

    private fun tutorialBegin(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val tutorialId = args?.get("tutorialId") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "tutorialId is required", null)
                return
            }
        DTDAnalytics.tutorialBegin(tutorialId)
        result.success(null)
    }

    private fun tutorialComplete(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val tutorialId = args?.get("tutorialId") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "tutorialId is required", null)
                return
            }
        DTDAnalytics.tutorialComplete(tutorialId)
        result.success(null)
    }

    private fun setUserAttributes(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val attributes = args?.get("attributes") as? Map<*, *>
            ?: run {
                result.error("INVALID_ARGUMENT", "attributes are required", null)
                return
            }
        DTDAnalytics.setUserAttributes(attributes as Map<String, Any>)
        result.success(null)
    }

    private fun getPushToken(result: Result) {
        // Android push token получается через FCM, не через devtodev SDK напрямую
        result.success(null)
    }

    private fun sendPushToken(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val token = args?.get("token") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "token is required", null)
                return
            }
        DTDAnalytics.sendPushToken(token)
        result.success(null)
    }

    private fun getABTestValue(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val testName = args?.get("testName") as? String
        val key = args?.get("key") as? String
        if (testName == null || key == null) {
            result.error("INVALID_ARGUMENT", "testName and key are required", null)
            return
        }
        val value = DTDAnalytics.getABTestValue(testName, key)
        result.success(value)
    }

    private fun getABTestValues(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val testName = args?.get("testName") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "testName is required", null)
                return
            }
        val values = DTDAnalytics.getABTestValues(testName)
        result.success(values)
    }

    private fun getRemoteConfigValue(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val key = args?.get("key") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "key is required", null)
                return
            }
        val value = DTDAnalytics.getRemoteConfigValue(key)
        result.success(value)
    }

    private fun getRemoteConfigValues(result: Result) {
        val values = DTDAnalytics.getRemoteConfigValues()
        result.success(values)
    }

    private fun parseLogLevel(level: String): DTDLogLevel {
        return when (level) {
            "none" -> DTDLogLevel.NO
            "error" -> DTDLogLevel.ERROR
            "warning" -> DTDLogLevel.WARNING
            "info" -> DTDLogLevel.INFO
            "debug" -> DTDLogLevel.DEBUG
            else -> DTDLogLevel.NO
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
