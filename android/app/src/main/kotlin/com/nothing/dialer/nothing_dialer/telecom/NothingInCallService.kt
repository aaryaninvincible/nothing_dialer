package com.nothing.dialer.nothing_dialer.telecom

import android.content.Intent
import android.telecom.Call
import android.telecom.CallAudioState
import android.telecom.InCallService
import com.nothing.dialer.nothing_dialer.MainActivity

class NothingInCallService : InCallService() {

    companion object {
        var instance: NothingInCallService? = null
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
    }

    override fun onCallAdded(call: Call) {
        super.onCallAdded(call)
        CallManager.updateCall(call)

        // Launch MainActivity so the incoming or active call UI is presented immediately
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("EXTRA_CALL_STATE", if (call.state == Call.STATE_RINGING) "INCOMING" else "ACTIVE")
        }
        startActivity(intent)
    }

    override fun onCallRemoved(call: Call) {
        super.onCallRemoved(call)
        CallManager.removeCall(call)
    }

    override fun onCallAudioStateChanged(audioState: CallAudioState?) {
        super.onCallAudioStateChanged(audioState)
        CallManager.currentCall?.let {
            CallManager.updateCall(it)
        }
    }

    fun setMute(muted: Boolean) {
        setMuted(muted)
    }

    fun setSpeaker(speaker: Boolean) {
        if (speaker) {
            setAudioRoute(CallAudioState.ROUTE_SPEAKER)
        } else {
            setAudioRoute(CallAudioState.ROUTE_EARPIECE)
        }
    }
}
