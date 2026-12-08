package com.fastcat.app.services

import android.annotation.SuppressLint
import android.app.Notification
import android.app.Notification.FOREGROUND_SERVICE_IMMEDIATE
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
import android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
import android.os.Build
import androidx.core.app.NotificationCompat
import com.fastcat.app.GlobalState
import com.fastcat.app.MainActivity
import com.fastcat.app.R
import com.fastcat.app.extensions.getActionPendingIntent
import com.fastcat.app.models.StartForegroundParams
import com.fastcat.app.models.VpnOptions

interface BaseServiceInterface {

    fun start(options: VpnOptions): Int

    fun stop()

    fun startForeground(params: StartForegroundParams, clockFormat: String?)
}

/** Builds the ongoing card entirely from a service sample, even with no Activity. */
internal class TrafficNotification(private val service: Service) {
    private val stopIntent = service.getActionPendingIntent("STOP")
    private val builder = NotificationCompat.Builder(service, GlobalState.NOTIFICATION_CHANNEL).apply {
        val openApp = Intent(service, MainActivity::class.java)
        setContentIntent(PendingIntent.getActivity(
            service, 0, openApp, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        ))
        setSmallIcon(R.drawable.ic)
        setCategory(NotificationCompat.CATEGORY_SERVICE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            foregroundServiceBehavior = FOREGROUND_SERVICE_IMMEDIATE
        }
        setOngoing(true)
        setShowWhen(false)
        setOnlyAlertOnce(true)
    }

    fun build(params: StartForegroundParams): Notification {
        val status = params.status?.takeIf { it.isNotBlank() }
        val duration = params.connectedAt?.let { start ->
            val seconds = (System.currentTimeMillis() - start).coerceAtLeast(0L) / 1000
            String.format(java.util.Locale.ROOT, "%02d:%02d:%02d",
                seconds / 3600, seconds / 60 % 60, seconds % 60)
        }
        val title = buildString {
            append(params.title)
            if (status != null) append(" · ").append(status)
            if (duration != null) append(" ").append(duration)
        }
        return builder.setContentTitle(title)
            .setContentText(params.content)
            .setStyle(NotificationCompat.BigTextStyle().bigText(params.content))
            .clearActions()
            .addAction(R.drawable.ic, params.stopLabel, stopIntent)
            .build()
    }
}

/** Promote a started service before the Flutter engine is ready for IPC. */
fun Service.startFastCatPlaceholderForeground() {
    NotificationCompat.Builder(this, GlobalState.NOTIFICATION_CHANNEL)
        .setSmallIcon(R.drawable.ic)
        .setContentTitle(getString(R.string.app_name))
        .setContentText(getString(R.string.app_name))
        .setCategory(NotificationCompat.CATEGORY_SERVICE)
        .setOngoing(true)
        .setShowWhen(false)
        .setOnlyAlertOnce(true)
        .build()
        .also { startForeground(it) }
}

@SuppressLint("ForegroundServiceType")
fun Service.startForeground(notification: Notification) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        val manager = getSystemService(NotificationManager::class.java)
        var channel = manager?.getNotificationChannel(GlobalState.NOTIFICATION_CHANNEL)
        if (channel == null) {
            channel = NotificationChannel(
                GlobalState.NOTIFICATION_CHANNEL, "SERVICE_CHANNEL", NotificationManager.IMPORTANCE_LOW
            )
            manager?.createNotificationChannel(channel)
        }
    }

    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
        try {
            val foregroundServiceType = if (this is FastCatVpnService) {
                FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            } else {
                FOREGROUND_SERVICE_TYPE_DATA_SYNC
            }
            startForeground(
                GlobalState.NOTIFICATION_ID, notification, foregroundServiceType
            )
        } catch (_: Exception) {
            startForeground(GlobalState.NOTIFICATION_ID, notification)
        }
    } else {
        startForeground(GlobalState.NOTIFICATION_ID, notification)
    }
}
