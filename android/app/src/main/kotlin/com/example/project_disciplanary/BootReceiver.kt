package com.example.project_disciplanary // ⚠️ CHANGE THIS TO YOUR PACKAGE NAME

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == "android.intent.action.QUICKBOOT_POWERON") {

            // We cannot launch the Alarm Screen directly from background on Android 10+
            // So we launch the MainActivity (Flutter Engine) which will run the
            // 'checkNotificationLaunch' logic we wrote earlier.

            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                // This triggers the app to open.
                // On newer Androids, this might be blocked unless "Display over other apps" is allowed.
                // If blocked, we rely on the user opening the app later.
                try {
                    context.startActivity(launchIntent)
                } catch (e: Exception) {
                    // Fail silently or log
                }
            }
        }
    }
}