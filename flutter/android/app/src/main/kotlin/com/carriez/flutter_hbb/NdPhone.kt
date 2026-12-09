package com.carriez.flutter_hbb

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.view.WindowManager
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Neo Desk: hiding the app from recents and screenshots, and the app lock. */
internal class NdPhone(private val activity: Activity) {
    private var pending: MethodChannel.Result? = null
    private val bubble by lazy { NdChatBubble(activity) }

    fun handle(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "nd_secure_window" -> {
                val flag = WindowManager.LayoutParams.FLAG_SECURE
                if (call.argument<Boolean>("on") == true) {
                    activity.window.addFlags(flag)
                } else {
                    activity.window.clearFlags(flag)
                }
                result.success(true)
            }
            "nd_lock_available" -> result.success(secure())
            "nd_network_cellular" -> result.success(cellular())
            "nd_chat_bubble" -> {
                bubble.show(call.argument<String>("name") ?: "", call.argument<String>("text") ?: "")
                result.success(true)
            }
            "nd_chat_notify" -> {
                NdChatNotify.labels(
                    call.argument<String>("me") ?: "Me",
                    call.argument<String>("reply") ?: "Reply",
                    call.argument<String>("channel") ?: "Chat"
                )
                NdChatNotify.show(
                    activity,
                    call.argument<Int>("id") ?: 0,
                    call.argument<String>("name") ?: "",
                    call.argument<String>("text") ?: ""
                )
                result.success(true)
            }
            "nd_chat_notify_clear" -> {
                NdChatNotify.clear(activity)
                result.success(true)
            }
            "nd_chat_bubble_hide" -> {
                bubble.remove()
                result.success(true)
            }
            "nd_unlock" -> unlock(
                call.argument<String>("title") ?: "",
                call.argument<String>("subtitle") ?: "",
                result
            )
            else -> return false
        }
        return true
    }

    @Suppress("DEPRECATION")
    private fun cellular(): Boolean {
        val cm = activity.getSystemService(Context.CONNECTIVITY_SERVICE) as android.net.ConnectivityManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val caps = cm.getNetworkCapabilities(cm.activeNetwork) ?: return false
            return caps.hasTransport(android.net.NetworkCapabilities.TRANSPORT_CELLULAR) &&
                !caps.hasTransport(android.net.NetworkCapabilities.TRANSPORT_WIFI)
        }
        return cm.activeNetworkInfo?.type == android.net.ConnectivityManager.TYPE_MOBILE
    }

    private fun keyguard() = activity.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager

    private fun secure(): Boolean = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
        keyguard().isDeviceSecure
    } else {
        keyguard().isKeyguardSecure
    }

    private fun unlock(title: String, subtitle: String, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("nd_unlock_busy", "Unlock already in progress", null)
            return
        }
        if (!secure()) {
            result.success(true)
            return
        }
        pending = result
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                prompt(title, subtitle)
            } else {
                @Suppress("DEPRECATION")
                val intent = keyguard().createConfirmDeviceCredentialIntent(title, subtitle)
                if (intent == null) {
                    finish(true)
                } else {
                    activity.startActivityForResult(intent, REQUEST_UNLOCK)
                }
            }
        } catch (error: Exception) {
            pending = null
            result.error("nd_unlock_failed", error.message, null)
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    @Suppress("DEPRECATION")
    private fun prompt(title: String, subtitle: String) {
        val builder = BiometricPrompt.Builder(activity).setTitle(title).setSubtitle(subtitle)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            builder.setAllowedAuthenticators(
                BiometricManager.Authenticators.BIOMETRIC_WEAK or
                    BiometricManager.Authenticators.DEVICE_CREDENTIAL
            )
        } else {
            builder.setDeviceCredentialAllowed(true)
        }
        builder.build().authenticate(
            CancellationSignal(),
            activity.mainExecutor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult?) {
                    finish(true)
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence?) {
                    finish(false)
                }
            }
        )
    }

    private fun finish(ok: Boolean) {
        val result = pending ?: return
        pending = null
        result.success(ok)
    }

    fun onResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != REQUEST_UNLOCK) return false
        finish(resultCode == Activity.RESULT_OK)
        return true
    }

    companion object {
        private const val REQUEST_UNLOCK = 0x4E44
    }
}
