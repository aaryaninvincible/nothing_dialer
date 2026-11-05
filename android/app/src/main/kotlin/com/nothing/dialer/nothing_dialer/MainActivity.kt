package com.nothing.dialer.nothing_dialer

import android.app.role.RoleManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.telecom.TelecomManager
import android.telephony.SubscriptionInfo
import android.telephony.SubscriptionManager
import androidx.core.app.ActivityCompat
import com.nothing.dialer.nothing_dialer.telecom.CallManager
import com.nothing.dialer.nothing_dialer.telecom.NothingInCallService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val TELECOM_CHANNEL = "com.nothing.dialer/telecom"
    private val CALL_EVENTS_CHANNEL = "com.nothing.dialer/call_events"
    private val REQUEST_CODE_DEFAULT_DIALER = 1001

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TELECOM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isDefaultDialer" -> {
                    val telecomManager = getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
                    val defaultDialer = telecomManager?.defaultDialerPackage
                    val isDefault = defaultDialer == packageName
                    result.success(isDefault)
                }

                "requestDefaultDialerRole" -> {
                    requestDefaultDialerRole()
                    result.success(true)
                }

                "makeCall" -> {
                    val number = call.argument<String>("phoneNumber")
                    val simSlot = call.argument<Int>("simSlot") ?: 0
                    if (number.isNullOrEmpty()) {
                        result.error("INVALID_NUMBER", "Phone number is empty", null)
                        return@setMethodCallHandler
                    }
                    val callIntent = Intent(Intent.ACTION_CALL).apply {
                        data = Uri.parse("tel:${Uri.encode(number)}")
                        // Dual-SIM support via SubscriptionManager if available
                        if (simSlot > 0) {
                            putExtra("simSlot", simSlot)
                            putExtra("com.android.phone.extra.slot", simSlot)
                        }
                    }
                    if (ActivityCompat.checkSelfPermission(this, android.Manifest.permission.CALL_PHONE) == PackageManager.PERMISSION_GRANTED) {
                        startActivity(callIntent)
                        result.success(true)
                    } else {
                        // Fallback to DIAL intent if CALL_PHONE permission not yet granted
                        val dialIntent = Intent(Intent.ACTION_DIAL).apply {
                            data = Uri.parse("tel:${Uri.encode(number)}")
                        }
                        startActivity(dialIntent)
                        result.success(false)
                    }
                }

                "answerCall" -> {
                    CallManager.answer()
                    result.success(true)
                }

                "endCall" -> {
                    CallManager.disconnect()
                    result.success(true)
                }

                "setMuted" -> {
                    val muted = call.argument<Boolean>("muted") ?: false
                    NothingInCallService.instance?.setMute(muted)
                    result.success(true)
                }

                "setSpeaker" -> {
                    val speaker = call.argument<Boolean>("speaker") ?: false
                    NothingInCallService.instance?.setSpeaker(speaker)
                    result.success(true)
                }

                "setHold" -> {
                    val hold = call.argument<Boolean>("hold") ?: false
                    CallManager.hold(hold)
                    result.success(true)
                }

                "sendDtmf" -> {
                    val digitStr = call.argument<String>("digit") ?: ""
                    if (digitStr.isNotEmpty()) {
                        CallManager.sendDtmf(digitStr[0])
                    }
                    result.success(true)
                }

                "getSimCards" -> {
                    val simList = mutableListOf<Map<String, Any>>()
                    if (ActivityCompat.checkSelfPermission(this, android.Manifest.permission.READ_PHONE_STATE) == PackageManager.PERMISSION_GRANTED) {
                        val subManager = getSystemService(Context.TELEPHONY_SUBSCRIPTION_SERVICE) as? SubscriptionManager
                        val activeSubscriptions = subManager?.activeSubscriptionInfoList
                        activeSubscriptions?.forEach { subInfo ->
                            simList.add(mapOf(
                                "id" to subInfo.subscriptionId,
                                "slotIndex" to subInfo.simSlotIndex,
                                "displayName" to (subInfo.displayName?.toString() ?: "SIM ${subInfo.simSlotIndex + 1}"),
                                "carrierName" to (subInfo.carrierName?.toString() ?: "Carrier"),
                                "countryIso" to (subInfo.countryIso ?: "")
                            ))
                        }
                    }
                    result.success(simList)
                }

                "getCallRecordingSupport" -> {
                    // Transparently report real Android system limitations as required
                    val sdkInt = Build.VERSION.SDK_INT
                    val manufacturer = Build.MANUFACTURER
                    val details = mapOf(
                        "isSystemRecordingSupported" to false, // Google disabled 2-way call audio capture in Android 10+
                        "sdkVersion" to sdkInt,
                        "manufacturer" to manufacturer,
                        "explanation" to "Android $sdkInt policy strictly restricts third-party apps from recording raw 2-way cellular voice call streams for security and privacy. Third-party dialers without system/OEM root cannot guarantee hardware-level call recording. Local audio note recording and file import are supported."
                    )
                    result.success(details)
                }

                else -> result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, CALL_EVENTS_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    CallManager.setEventSink(events)
                }

                override fun onCancel(arguments: Any?) {
                    CallManager.setEventSink(null)
                }
            }
        )
    }

    private fun requestDefaultDialerRole() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roleManager = getSystemService(RoleManager::class.java)
            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_DIALER)) {
                if (!roleManager.isRoleHeld(RoleManager.ROLE_DIALER)) {
                    val intent = roleManager.createRequestRoleIntent(RoleManager.ROLE_DIALER)
                    startActivityForResult(intent, REQUEST_CODE_DEFAULT_DIALER)
                }
            }
        } else {
            val telecomManager = getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
            if (telecomManager != null && telecomManager.defaultDialerPackage != packageName) {
                val intent = Intent(TelecomManager.ACTION_CHANGE_DEFAULT_DIALER).apply {
                    putExtra(TelecomManager.EXTRA_CHANGE_DEFAULT_DIALER_PACKAGE_NAME, packageName)
                }
                startActivity(intent)
            }
        }
    }
}
