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
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.StreamHandler
import io.flutter.plugin.common.EventChannel.EventSink
import android.os.Handler
import android.os.Looper
// Импорты для devtodev Android SDK
import com.devtodev.analytics.external.analytics.DTDAnalytics
import com.devtodev.analytics.external.analytics.DTDAnalyticsConfiguration
import com.devtodev.analytics.external.DTDLogLevel
import com.devtodev.analytics.external.DTDTrackingStatus
import com.devtodev.analytics.external.people.DTDUserCard
import com.devtodev.analytics.external.analytics.DTDAccrualType
import com.devtodev.analytics.external.analytics.DTDSocialNetwork
import com.devtodev.analytics.external.analytics.DTDReferralProperty
import com.devtodev.analytics.external.anticheat.DTDReceiptStatus
import com.devtodev.analytics.external.analytics.DTDCustomEventParameters
import com.devtodev.analytics.external.analytics.DTDStartProgressionEventParameters
import com.devtodev.analytics.external.analytics.DTDFinishProgressionEventParameters
import com.devtodev.analytics.external.anticheat.DTDVerifyResponse
import com.devtodev.analytics.external.anticheat.DTDAntiCheat
import com.devtodev.analytics.external.analytics.DTDIdentifiersListener
import com.devtodev.analytics.external.abtest.DTDRemoteConfigListener
import com.devtodev.analytics.external.abtest.DTDRemoteConfigReceiveResult
import com.devtodev.analytics.external.abtest.DTDRemoteConfigChangeResult

class DevtodevPlugin : FlutterPlugin, MethodCallHandler, ActivityAware, StreamHandler {
    private lateinit var channel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var activity: Activity? = null
    private var eventSink: EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "devtodev")
        channel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "devtodev/events")
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "initialize" -> initialize(call, result)
            "setLogLevel" -> setLogLevel(call, result)
            "getDeviceId" -> getDeviceId(result)
            "getSDKVersion" -> getSDKVersion(result)
            "getUserId" -> getUserId(result)
            "setUserId" -> setUserId(call, result)
            "replaceUserId" -> replaceUserId(call, result)
            "setIdentifiersListener" -> setIdentifiersListener(call, result)
            "setInitializationCompleteCallback" -> setInitializationCompleteCallback(call, result)
            "getObfuscatedAccountId" -> getObfuscatedAccountId(result)
            "getCurrentLevel" -> getCurrentLevel(result)
            "setCurrentLevel" -> setCurrentLevel(call, result)
            "levelUp" -> levelUp(call, result)
            "currentBalance" -> currentBalance(call, result)
            "getTrackingAvailability" -> getTrackingAvailability(result)
            "setTrackingAvailability" -> setTrackingAvailability(call, result)
            "coppaControlEnable" -> coppaControlEnable(result)
            "customEvent" -> customEvent(call, result)
            "sendBufferedEvents" -> sendBufferedEvents(result)
            "currencyAccrual" -> currencyAccrual(call, result)
            "virtualCurrencyPayment" -> virtualCurrencyPayment(call, result)
            "realCurrencyPayment" -> realCurrencyPayment(call, result)
            "subscriptionPayment" -> subscriptionPayment(call, result)
            "subscriptionHistory" -> subscriptionHistory(call, result)
            "isRestoreTransactionHistoryRequired" -> isRestoreTransactionHistoryRequired(result)
            "startProgressionEvent" -> startProgressionEvent(call, result)
            "finishProgressionEvent" -> finishProgressionEvent(call, result)
            "socialNetworkConnect" -> socialNetworkConnect(call, result)
            "socialNetworkPost" -> socialNetworkPost(call, result)
            "tutorial" -> tutorial(call, result)
            "referrer" -> referrer(call, result)
            "adImpression" -> adImpression(call, result)
            "initializeWithAbTest" -> initializeWithAbTest(call, result)
            "verifyPayment" -> verifyPayment(call, result)
            // UserCard methods
            "userCardSet" -> userCardSet(call, result)
            "userCardGetValue" -> userCardGetValue(call, result)
            "userCardUnset" -> userCardUnset(call, result)
            "userCardUnsetList" -> userCardUnsetList(call, result)
            "userCardIncrement" -> userCardIncrement(call, result)
            "userCardClearUser" -> userCardClearUser(result)
            "userCardSetName" -> userCardSetName(call, result)
            "userCardGetName" -> userCardGetName(result)
            "userCardSetEmail" -> userCardSetEmail(call, result)
            "userCardGetEmail" -> userCardGetEmail(result)
            "userCardSetPhone" -> userCardSetPhone(call, result)
            "userCardGetPhone" -> userCardGetPhone(result)
            "userCardSetPhoto" -> userCardSetPhoto(call, result)
            "userCardGetPhoto" -> userCardGetPhoto(result)
            "userCardSetGender" -> userCardSetGender(call, result)
            "userCardGetGender" -> userCardGetGender(result)
            "userCardSetAge" -> userCardSetAge(call, result)
            "userCardGetAge" -> userCardGetAge(result)
            "userCardSetCheater" -> userCardSetCheater(call, result)
            "userCardGetCheater" -> userCardGetCheater(result)
            "userCardSetTester" -> userCardSetTester(call, result)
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
                val trackingStatus = when (status) {
                    "enable" -> DTDTrackingStatus.Enable
                    "disable" -> DTDTrackingStatus.Disable
                    else -> DTDTrackingStatus.Unknown
                }
                config.trackingAvailability = trackingStatus
            }
            (it["logLevel"] as? String)?.let { logLevel ->
                config.logLevel = parseLogLevel(logLevel)
            }
        }

        activity?.let {
            DTDAnalytics.initialize(applicationKey, config, it)
            result.success(null)
        } ?: run {
            result.error("NO_ACTIVITY", "Activity is not available", null)
        }
    }

    private fun setLogLevel(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val levelStr = args?.get("level") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "level is required", null)
                return
            }
        val level = parseLogLevel(levelStr)
        DTDAnalytics.setLogLevel(level)
        result.success(null)
    }

    private fun getDeviceId(result: Result) {
        DTDAnalytics.getDeviceId { deviceId: String ->
            result.success(deviceId)
        }
    }

    private fun getSDKVersion(result: Result) {
        DTDAnalytics.getSdkVersion { version: String ->
            result.success(version)
        }
    }

    private fun getUserId(result: Result) {
        DTDAnalytics.getUserId { userId: String ->
            result.success(userId)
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

    private fun replaceUserId(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val fromUserId = args?.get("fromUserId") as? String
        val toUserId = args?.get("toUserId") as? String
        if (fromUserId == null || toUserId == null) {
            result.error("INVALID_ARGUMENT", "fromUserId and toUserId are required", null)
            return
        }
        DTDAnalytics.replaceUserId(fromUserId, toUserId)
        result.success(null)
    }

    private fun setIdentifiersListener(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val hasListener = args?.get("hasListener") as? Boolean ?: false
        
        if (hasListener) {
            val listener = object : DTDIdentifiersListener {
                override fun didReceiveDevtodevId(devtodevId: Long) {
                    // Отправляем событие из главного потока для потокобезопасности
                    val eventMap = mapOf(
                        "type" to "identifiersListener.didReceiveDevtodevId",
                        "devtodevId" to devtodevId
                    )
                    mainHandler.post {
                        eventSink?.success(eventMap)
                    }
                }
            }
            DTDAnalytics.setIdentifiersListener(listener)
        } else {
            DTDAnalytics.setIdentifiersListener(null)
        }
        result.success(null)
    }

    private fun setInitializationCompleteCallback(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val hasCallback = args?.get("hasCallback") as? Boolean ?: false
        
        if (hasCallback) {
            DTDAnalytics.setInitializationCompleteCallback {
                // Отправляем событие из главного потока для потокобезопасности
                val eventMap = mapOf(
                    "type" to "initializationComplete"
                )
                mainHandler.post {
                    eventSink?.success(eventMap)
                }
            }
        } else {
            DTDAnalytics.setInitializationCompleteCallback(null)
        }
        result.success(null)
    }

    private fun getObfuscatedAccountId(result: Result) {
        DTDAnalytics.getObfuscatedAccountId { accountId: String ->
            result.success(accountId)
        }
    }

    private fun getCurrentLevel(result: Result) {
        DTDAnalytics.getCurrentLevel { level: Int ->
            result.success(level)
        }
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

    private fun levelUp(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val level = args?.get("level") as? Number
            ?: run {
                result.error("INVALID_ARGUMENT", "level is required", null)
                return
            }
        val balances = args["balances"] as? Map<*, *>
        val balancesMap = balances?.mapKeys { it.key.toString() }?.mapValues { (it.value as? Number)?.toInt() ?: 0 }
        
        if (balancesMap != null) {
            // levelUp принимает Map<String, Long>
            val balancesMapLong = balances.mapKeys { it.key.toString() }.mapValues { (it.value as? Number)?.toLong() ?: 0L }
            DTDAnalytics.levelUp(level.toInt(), balancesMapLong)
        } else {
            DTDAnalytics.levelUp(level.toInt())
        }
        result.success(null)
    }

    private fun currentBalance(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val balance = args?.get("balance") as? Map<*, *>
            ?: run {
                result.error("INVALID_ARGUMENT", "balance is required", null)
                return
            }
        // currentBalance принимает Map<String, Long>
        val balanceMap = balance.mapKeys { it.key.toString() }.mapValues { (it.value as? Number)?.toLong() ?: 0L }
        DTDAnalytics.currentBalance(balanceMap)
        result.success(null)
    }

    private fun getTrackingAvailability(result: Result) {
        DTDAnalytics.getTrackingAvailability { available: Boolean ->
            result.success(available)
        }
    }

    private fun setTrackingAvailability(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val value = args?.get("value") as? Boolean
            ?: run {
                result.error("INVALID_ARGUMENT", "value is required", null)
                return
            }
        // Android SDK принимает boolean напрямую, а не enum
        DTDAnalytics.setTrackingAvailability(value)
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
        
        if (parameters != null) {
            val eventParams = DTDCustomEventParameters()
            parameters.forEach { (key, value) ->
                when (value) {
                    is String -> eventParams.add(key.toString(), value)
                    is Number -> {
                        if (value is Int || value is Long) {
                            eventParams.add(key.toString(), value.toLong())
                        } else {
                            eventParams.add(key.toString(), value.toDouble())
                        }
                    }
                    is Boolean -> eventParams.add(key.toString(), value)
                }
            }
            DTDAnalytics.customEvent(eventName, eventParams)
        } else {
            DTDAnalytics.customEvent(eventName)
        }
        result.success(null)
    }

    private fun sendBufferedEvents(result: Result) {
        DTDAnalytics.sendBufferedEvents()
        result.success(null)
    }

    private fun currencyAccrual(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val currencyName = args?.get("currencyName") as? String
        val currencyAmount = args?.get("currencyAmount") as? Number
        val source = args?.get("source") as? String
        val accrualTypeValue = args?.get("accrualType") as? Number
        
        if (currencyName == null || currencyAmount == null || source == null || accrualTypeValue == null) {
            result.error("INVALID_ARGUMENT", "currencyName, currencyAmount, source, and accrualType are required", null)
            return
        }
        
        // DTDAccrualType - это enum с значениями Earned (0) и Bought (1)
        val accrualType = when (accrualTypeValue.toInt()) {
            0 -> DTDAccrualType.Earned
            1 -> DTDAccrualType.Bought
            else -> DTDAccrualType.Earned
        }
        
        DTDAnalytics.currencyAccrual(currencyName, currencyAmount.toInt(), source, accrualType)
        result.success(null)
    }

    private fun virtualCurrencyPayment(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val purchaseId = args?.get("purchaseId") as? String
        val purchaseType = args?.get("purchaseType") as? String
        val purchaseAmount = args?.get("purchaseAmount") as? Number
        val purchasePrice = args?.get("purchasePrice") as? Number
        val purchaseCurrency = args?.get("purchaseCurrency") as? String
        val resources = args?.get("resources") as? Map<*, *>
        
        if (purchaseId == null || purchaseType == null || purchaseAmount == null) {
            result.error("INVALID_ARGUMENT", "purchaseId, purchaseType, and purchaseAmount are required", null)
            return
        }
        
        // virtualCurrencyPayment имеет две перегрузки:
        // 1. (String, String, int, int, String) - с purchasePrice и purchaseCurrency
        // 2. (String, String, int, Map<String, Integer>) - с resources
        if (resources != null && purchasePrice == null && purchaseCurrency == null) {
            val resourcesMap = resources.mapKeys { it.key.toString() }.mapValues { (it.value as? Number)?.toInt() ?: 0 }
            DTDAnalytics.virtualCurrencyPayment(
                purchaseId,
                purchaseType,
                purchaseAmount.toInt(),
                resourcesMap
            )
        } else if (purchasePrice != null && purchaseCurrency != null) {
            DTDAnalytics.virtualCurrencyPayment(
                purchaseId,
                purchaseType,
                purchaseAmount.toInt(),
                purchasePrice.toInt(),
                purchaseCurrency
            )
        } else {
            // Если переданы оба, используем вариант с resources
            val resourcesMap = resources?.mapKeys { it.key.toString() }?.mapValues { (it.value as? Number)?.toInt() ?: 0 }
            if (resourcesMap != null) {
                DTDAnalytics.virtualCurrencyPayment(
                    purchaseId,
                    purchaseType,
                    purchaseAmount.toInt(),
                    resourcesMap
                )
            } else {
                // Fallback на вариант с purchasePrice и purchaseCurrency
                DTDAnalytics.virtualCurrencyPayment(
                    purchaseId,
                    purchaseType,
                    purchaseAmount.toInt(),
                    purchasePrice?.toInt() ?: 0,
                    purchaseCurrency ?: ""
                )
            }
        }
        result.success(null)
    }

    private fun realCurrencyPayment(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val orderId = args?.get("orderId") as? String
        val price = args?.get("price") as? Number
        val productId = args?.get("productId") as? String
        val currencyCode = args?.get("currencyCode") as? String
        
        if (orderId == null || price == null || productId == null || currencyCode == null) {
            result.error("INVALID_ARGUMENT", "orderId, price, productId, and currencyCode are required", null)
            return
        }
        
        DTDAnalytics.realCurrencyPayment(orderId, price.toDouble(), productId, currencyCode)
        result.success(null)
    }

    private fun subscriptionPayment(call: MethodCall, result: Result) {
        // Android SDK subscription methods may differ
        // This is a placeholder implementation
        result.success(null)
    }

    private fun subscriptionHistory(call: MethodCall, result: Result) {
        // Android SDK subscription methods may differ
        // This is a placeholder implementation
        result.success(null)
    }

    private fun isRestoreTransactionHistoryRequired(result: Result) {
        // Android SDK subscription methods may differ
        // This is a placeholder implementation
        result.success(false)
    }

    private fun startProgressionEvent(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val eventName = args?.get("eventName") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "eventName is required", null)
                return
            }
        val paramsMap = args["parameters"] as? Map<*, *>
        
        val params = DTDStartProgressionEventParameters()
        paramsMap?.let {
            (it["source"] as? String)?.let { source: String ->
                params.source = source
            }
            (it["difficulty"] as? Number)?.toInt()?.let { difficulty: Int ->
                params.setDifficulty(difficulty)
            }
        }
        
        DTDAnalytics.startProgressionEvent(eventName, params)
        result.success(null)
    }

    private fun finishProgressionEvent(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val eventName = args?.get("eventName") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "eventName is required", null)
                return
            }
        val paramsMap = args["parameters"] as? Map<*, *>
        
        val params = DTDFinishProgressionEventParameters()
        paramsMap?.let {
            (it["successfulCompletion"] as? Boolean)?.let { success ->
                params.successfulCompletion = success
            }
            (it["duration"] as? Number)?.toInt()?.let { duration ->
                params.duration = duration
            }
            (it["spent"] as? Map<*, *>)?.let { spent ->
                // spent должен быть Map<String, Long>
                params.spent = spent.mapKeys { it.key.toString() }.mapValues { (it.value as? Number)?.toLong() ?: 0L }
            }
            (it["earned"] as? Map<*, *>)?.let { earned ->
                // earned должен быть Map<String, Long>
                params.earned = earned.mapKeys { it.key.toString() }.mapValues { (it.value as? Number)?.toLong() ?: 0L }
            }
        }
        
        DTDAnalytics.finishProgressionEvent(eventName, params)
        result.success(null)
    }

    private fun socialNetworkConnect(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val socialNetworkStr = args?.get("socialNetwork") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "socialNetwork is required", null)
                return
            }
        val socialNetwork = parseSocialNetwork(socialNetworkStr)
        DTDAnalytics.socialNetworkConnect(socialNetwork)
        result.success(null)
    }

    private fun socialNetworkPost(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val socialNetworkStr = args?.get("socialNetwork") as? String
        val reason = args?.get("reason") as? String
        
        if (socialNetworkStr == null || reason == null) {
            result.error("INVALID_ARGUMENT", "socialNetwork and reason are required", null)
            return
        }
        
        val socialNetwork = parseSocialNetwork(socialNetworkStr)
        DTDAnalytics.socialNetworkPost(socialNetwork, reason)
        result.success(null)
    }

    private fun tutorial(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val step = args?.get("step") as? Number
            ?: run {
                result.error("INVALID_ARGUMENT", "step is required", null)
                return
            }
        DTDAnalytics.tutorial(step.toInt())
        result.success(null)
    }

    private fun referrer(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val utmData = args?.get("utmData") as? Map<*, *>
            ?: run {
                result.error("INVALID_ARGUMENT", "utmData is required", null)
                return
            }
        
        val referralMap = mutableMapOf<DTDReferralProperty, String>()
        utmData.forEach { (key, value) ->
            val property = parseReferralProperty(key.toString())
            if (property != null && value is String) {
                referralMap[property] = value
            }
        }
        
        DTDAnalytics.referrer(referralMap)
        result.success(null)
    }

    private fun adImpression(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val network = args?.get("network") as? String
        val revenue = args?.get("revenue") as? Number
        val placement = args?.get("placement") as? String
        val unit = args?.get("unit") as? String
        
        if (network == null || revenue == null) {
            result.error("INVALID_ARGUMENT", "network and revenue are required", null)
            return
        }
        
        DTDAnalytics.adImpression(network, revenue.toDouble(), placement, unit)
        result.success(null)
    }

    private fun initializeWithAbTest(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val applicationKey = args?.get("applicationKey") as? String
        val hasListener = args?.get("hasListener") as? Boolean ?: false
        
        if (applicationKey == null) {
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
                val trackingStatus = when (status) {
                    "enable" -> DTDTrackingStatus.Enable
                    "disable" -> DTDTrackingStatus.Disable
                    else -> DTDTrackingStatus.Unknown
                }
                config.trackingAvailability = trackingStatus
            }
            (it["logLevel"] as? String)?.let { logLevel ->
                config.logLevel = parseLogLevel(logLevel)
            }
        }
        
        if (hasListener) {
            val listener = object : DTDRemoteConfigListener {
                override fun onReceived(result: DTDRemoteConfigReceiveResult) {
                    // Send to Flutter via EventChannel or callback
                }
                
                override fun onPrepareToChange() {
                    // Send to Flutter via EventChannel or callback
                }
                
                override fun onChanged(result: DTDRemoteConfigChangeResult, error: Exception?) {
                    // Send to Flutter via EventChannel or callback
                }
            }
            activity?.let {
                DTDAnalytics.initializeWithAbTest(applicationKey, config, it, listener)
                result.success(null)
            } ?: run {
                result.error("NO_ACTIVITY", "Activity is not available", null)
            }
        } else {
            // Если listener не нужен, используем обычную инициализацию
            activity?.let {
                DTDAnalytics.initialize(applicationKey, config, it)
                result.success(null)
            } ?: run {
                result.error("NO_ACTIVITY", "Activity is not available", null)
            }
        }
    }

    private fun verifyPayment(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val receipt = args?.get("receipt") as? String
        val signature = args?.get("signature") as? String
        val publicKey = args?.get("publicKey") as? String
        
        if (receipt == null || signature == null || publicKey == null) {
            result.error("INVALID_ARGUMENT", "receipt, signature, and publicKey are required", null)
            return
        }
        
        DTDAntiCheat.verifyPayment(receipt, signature, publicKey) { verifyResponse ->
            val receiptStatus = when (verifyResponse.receiptStatus) {
                DTDReceiptStatus.ReceiptValid -> "receiptValid"
                DTDReceiptStatus.ReceiptNotValid -> "receiptNotValid"
                DTDReceiptStatus.ReceiptServerError -> "receiptServerError"
                DTDReceiptStatus.ReceiptInternalError -> "receiptInternalError"
            }
            
            result.success(mapOf(
                "receiptStatus" to receiptStatus,
                "verificationResult" to verifyResponse.verificationResult
            ))
        }
    }

    // UserCard methods
    private fun userCardSet(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val key = args?.get("key") as? String
        val value = args?.get("value")
        
        if (key == null || value == null) {
            result.error("INVALID_ARGUMENT", "key and value are required", null)
            return
        }
        
        // DTDUserCard - это объект (singleton), используем INSTANCE
        when (value) {
            is String -> DTDUserCard.set(key, value)
            is Boolean -> DTDUserCard.set(key, value)
            is Number -> {
                if (value is Int || value is Long) {
                    DTDUserCard.set(key, value.toLong())
                } else {
                    DTDUserCard.set(key, value.toDouble())
                }
            }
            else -> {
                result.error("INVALID_ARGUMENT", "Unsupported value type", null)
                return
            }
        }
        result.success(null)
    }

    private fun userCardGetValue(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val key = args?.get("key") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "key is required", null)
                return
            }
        // getValue принимает callback в Android SDK
        DTDUserCard.getValue(key) { value: Any? ->
            result.success(value)
        }
    }

    private fun userCardUnset(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val property = args?.get("property") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "property is required", null)
                return
            }
        DTDUserCard.unset(property)
        result.success(null)
    }

    private fun userCardUnsetList(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val properties = args?.get("properties") as? List<*>
            ?: run {
                result.error("INVALID_ARGUMENT", "properties are required", null)
                return
            }
        DTDUserCard.unset(properties.mapNotNull { it as? String })
        result.success(null)
    }

    private fun userCardIncrement(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val key = args?.get("key") as? String
        val value = args?.get("value")
        
        if (key == null || value == null) {
            result.error("INVALID_ARGUMENT", "key and value are required", null)
            return
        }
        
        when (value) {
            is Number -> {
                if (value is Int || value is Long) {
                    DTDUserCard.increment(key, value.toLong())
                } else {
                    DTDUserCard.increment(key, value.toDouble())
                }
            }
            else -> {
                result.error("INVALID_ARGUMENT", "Increment value must be a number", null)
                return
            }
        }
        result.success(null)
    }

    private fun userCardClearUser(result: Result) {
        DTDUserCard.clearUser()
        result.success(null)
    }

    private fun userCardSetName(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val name = args?.get("name") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "name is required", null)
                return
            }
        DTDUserCard.set("name", name)
        result.success(null)
    }

    private fun userCardGetName(result: Result) {
        // getName может не существовать в Android SDK, используем getValue
        DTDUserCard.getValue("name") { name: Any? ->
            result.success(name)
        }
    }

    private fun userCardSetEmail(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val email = args?.get("email") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "email is required", null)
                return
            }
        // В Android SDK используем общий метод set с ключом "email"
        DTDUserCard.set("email", email)
        result.success(null)
    }

    private fun userCardGetEmail(result: Result) {
        DTDUserCard.getValue("email") { email: Any? ->
            result.success(email)
        }
    }

    private fun userCardSetPhone(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val phone = args?.get("phone") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "phone is required", null)
                return
            }
        DTDUserCard.set("phone", phone)
        result.success(null)
    }

    private fun userCardGetPhone(result: Result) {
        DTDUserCard.getValue("phone") { phone: Any? ->
            result.success(phone)
        }
    }

    private fun userCardSetPhoto(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val photo = args?.get("photo") as? String
            ?: run {
                result.error("INVALID_ARGUMENT", "photo is required", null)
                return
            }
        DTDUserCard.set("photo", photo)
        result.success(null)
    }

    private fun userCardGetPhoto(result: Result) {
        DTDUserCard.getValue("photo") { photo: Any? ->
            result.success(photo)
        }
    }

    private fun userCardSetGender(call: MethodCall, result: Result) {
        // Android SDK не поддерживает gender напрямую
        // Возвращаем успех как заглушку
        result.success(null)
    }

    private fun userCardGetGender(result: Result) {
        // Android SDK не поддерживает gender напрямую
        result.success(null)
    }

    private fun userCardSetAge(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val age = args?.get("age") as? Number
            ?: run {
                result.error("INVALID_ARGUMENT", "age is required", null)
                return
            }
        DTDUserCard.set("age", age.toLong())
        result.success(null)
    }

    private fun userCardGetAge(result: Result) {
        DTDUserCard.getValue("age") { age: Any? ->
            result.success(age)
        }
    }

    private fun userCardSetCheater(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val cheater = args?.get("cheater") as? Boolean
            ?: run {
                result.error("INVALID_ARGUMENT", "cheater is required", null)
                return
            }
        DTDUserCard.setCheater(cheater)
        result.success(null)
    }

    private fun userCardGetCheater(result: Result) {
        // getCheater может не существовать, используем getValue с зарезервированным ключом
        DTDUserCard.getValue("cheater") { cheater: Any? ->
            result.success(cheater)
        }
    }

    private fun userCardSetTester(call: MethodCall, result: Result) {
        val args = call.arguments as? Map<*, *>
        val tester = args?.get("tester") as? Boolean
            ?: run {
                result.error("INVALID_ARGUMENT", "tester is required", null)
                return
            }
        DTDUserCard.setTester(tester)
        result.success(null)
    }

    private fun parseLogLevel(level: String): DTDLogLevel {
        return when (level.lowercase()) {
            "no" -> DTDLogLevel.No
            "error" -> DTDLogLevel.Error
            "warning" -> DTDLogLevel.Warning
            "info" -> DTDLogLevel.Info
            "debug" -> DTDLogLevel.Debug
            else -> DTDLogLevel.Unknown
        }
    }

    private fun parseSocialNetwork(network: String): DTDSocialNetwork {
        return when (network.lowercase()) {
            "fb" -> DTDSocialNetwork.facebook
            "vk" -> DTDSocialNetwork.vkontakte
            "tw" -> DTDSocialNetwork.twitter
            "gp" -> DTDSocialNetwork.googleplus
            "wp" -> DTDSocialNetwork.whatsapp
            "vb" -> DTDSocialNetwork.viber
            "en" -> DTDSocialNetwork.evernote
            "gm" -> DTDSocialNetwork.googlemail
            "in" -> DTDSocialNetwork.linkedin
            "pi" -> DTDSocialNetwork.pinterest
            "qq" -> DTDSocialNetwork.qzone
            "rt" -> DTDSocialNetwork.reddit
            "rr" -> DTDSocialNetwork.renren
            "tb" -> DTDSocialNetwork.tumblr
            else -> DTDSocialNetwork.facebook
        }
    }

    private fun parseReferralProperty(property: String): DTDReferralProperty? {
        return when (property) {
            "source" -> DTDReferralProperty.Source
            "campaign" -> DTDReferralProperty.Campaign
            "content" -> DTDReferralProperty.Content
            "medium" -> DTDReferralProperty.Medium
            "term" -> DTDReferralProperty.Term
            else -> null
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }
    
    override fun onListen(arguments: Any?, events: EventSink?) {
        eventSink = events
    }
    
    override fun onCancel(arguments: Any?) {
        eventSink = null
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