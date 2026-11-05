package com.nothing.dialer.nothing_dialer.telecom

import android.os.Build
import android.telecom.Call
import android.telecom.CallAudioState
import android.telecom.VideoProfile
import io.flutter.plugin.common.EventChannel

object CallManager {
    var currentCall: Call? = null
    private var eventSink: EventChannel.EventSink? = null

    fun setEventSink(sink: EventChannel.EventSink?) {
        this.eventSink = sink
        sendCurrentState()
    }

    private val callCallback = object : Call.Callback() {
        override fun onStateChanged(call: Call, state: Int) {
            super.onStateChanged(call, state)
            notifyCallUpdate(call)
        }

        override fun onDetailsChanged(call: Call, details: Call.Details) {
            super.onDetailsChanged(call, details)
            notifyCallUpdate(call)
        }
    }

    fun updateCall(call: Call?) {
        currentCall?.unregisterCallback(callCallback)
        currentCall = call
        currentCall?.registerCallback(callCallback)
        currentCall?.let { notifyCallUpdate(it) } ?: run {
            eventSink?.success(mapOf(
                "state" to "DISCONNECTED",
                "number" to "",
                "callerName" to "",
                "isMuted" to false,
                "isSpeaker" to false,
                "isHolding" to false
            ))
        }
    }

    fun removeCall(call: Call) {
        if (currentCall == call) {
            currentCall?.unregisterCallback(callCallback)
            currentCall = null
            eventSink?.success(mapOf(
                "state" to "DISCONNECTED",
                "number" to "",
                "callerName" to "",
                "isMuted" to false,
                "isSpeaker" to false,
                "isHolding" to false
            ))
        }
    }

    private fun sendCurrentState() {
        currentCall?.let { notifyCallUpdate(it) }
    }

    private fun notifyCallUpdate(call: Call) {
        val stateString = when (call.state) {
            Call.STATE_RINGING -> "RINGING"
            Call.STATE_DIALING -> "DIALING"
            Call.STATE_CONNECTING -> "CONNECTING"
            Call.STATE_ACTIVE -> "ACTIVE"
            Call.STATE_HOLDING -> "HOLDING"
            Call.STATE_DISCONNECTED -> "DISCONNECTED"
            Call.STATE_DISCONNECTING -> "DISCONNECTING"
            else -> "UNKNOWN"
        }

        val handle = call.details?.handle
        val number = handle?.schemeSpecificPart ?: ""
        val callerName = call.details?.callerDisplayName ?: ""

        val callAudioState = NothingInCallService.instance?.callAudioState
        val isMuted = callAudioState?.isMuted ?: false
        val isSpeaker = callAudioState?.route == CallAudioState.ROUTE_SPEAKER

        eventSink?.success(mapOf(
            "state" to stateString,
            "number" to number,
            "callerName" to callerName,
            "isMuted" to isMuted,
            "isSpeaker" to isSpeaker,
            "isHolding" to (call.state == Call.STATE_HOLDING),
            "connectTimeMillis" to (call.details?.connectTimeMillis ?: 0L)
        ))
    }

    fun answer() {
        currentCall?.answer(VideoProfile.STATE_AUDIO_ONLY)
    }

    fun disconnect() {
        currentCall?.disconnect()
    }

    fun hold(hold: Boolean) {
        if (hold) {
            currentCall?.hold()
        } else {
            currentCall?.unhold()
        }
    }

    fun sendDtmf(digit: Char) {
        currentCall?.playDtmfTone(digit)
        currentCall?.stopDtmfTone()
    }
}
