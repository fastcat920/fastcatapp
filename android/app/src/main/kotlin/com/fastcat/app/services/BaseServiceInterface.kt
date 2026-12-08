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
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import com.fastcat.app.GlobalState
import com.fastcat.app.MainActivity
import com.fastcat.app.R
import com.fastcat.app.extensions.getActionPendingIntent
import com.fastcat.app.models.StartForegroundParams
import com.fastcat.app.models.VpnOptions
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async

interface BaseServiceInterface {

    fun start(options: VpnOptions): Int

    fun stop()

    suspend fun startForeground(params: StartForegroundParams, clockFormat: String?)
}

fun Service.createFastCatNotificationBuilder(): Deferred<NotificationCompat.Builder> =
    CoroutineScope(Dispatchers.Main).async {
        val stopText = GlobalState.getText("stop")
        val intent = Intent(this@createFastCatNotificationBuilder, MainActivity::class.java)

        val pendingIntent = if (Build.VERSION.SDK_INT >= 31) {
            PendingIntent.getActivity(
                this@createFastCatNotificationBuilder,
                0,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        } else {
            PendingIntent.getActivity(
                this@createFastCatNotificationBuilder, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT
            )
        }

        with(
            NotificationCompat.Builder(
                this@createFastCatNotificationBuilder, GlobalState.NOTIFICATION_CHANNEL
            )
        ) {
            setSmallIcon(R.drawable.ic)
            setContentTitle(getString(R.string.app_name))
            setContentIntent(pendingIntent)
            setCategory(NotificationCompat.CATEGORY_SERVICE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                foregroundServiceBehavior = FOREGROUND_SERVICE_IMMEDIATE
            }
            setOngoing(true)
            addAction(
                0, stopText, getActionPendingIntent("STOP")
            )
            setShowWhen(false)
            setOnlyAlertOnce(true)
        }
    }

fun Service.trafficNotification(
    builder: NotificationCompat.Builder, params: StartForegroundParams, clockFormat: String?
): Notification {
    val views = RemoteViews(packageName, R.layout.notification_traffic)
    views.setTextViewText(R.id.traffic_brand, params.title)
    views.setTextViewText(R.id.traffic_status, params.status)
    views.setTextViewText(R.id.traffic_rates, params.content)
    val start = params.connectedAt
    views.setViewVisibility(R.id.traffic_clock, if (start == null) View.GONE else View.VISIBLE)
    if (start != null) {
        val elapsed = (System.currentTimeMillis() - start).coerceAtLeast(0L)
        views.setChronometer(R.id.traffic_clock, SystemClock.elapsedRealtime() - elapsed, clockFormat, true)
    }
    return builder.setContentTitle(params.title)
        .setContentText(params.content)
        .setStyle(NotificationCompat.DecoratedCustomViewStyle())
        .setCustomContentView(views)
        .setCustomBigContentView(views)
        .build()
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
