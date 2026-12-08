package com.fastcat.app.services

import android.annotation.SuppressLint
import android.app.Service
import android.content.Intent
import android.os.Binder
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import com.fastcat.app.GlobalState
import com.fastcat.app.models.StartForegroundParams
import com.fastcat.app.models.VpnOptions


class FastCatService : Service(), BaseServiceInterface {
    override fun onCreate() {
        super.onCreate()
        startFastCatPlaceholderForeground()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (VpnRecoveryStore.isDesiredRunning()) {
            GlobalState.initServiceEngine(
                forceQuickStart = true,
                recoveryOptionsJson = VpnRecoveryStore.getOptionsJson(),
            )
        }
        return START_STICKY
    }

    override fun start(options: VpnOptions) = 0

    override fun stop() {
        stopSelf()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        }
    }
    
    private var cachedBuilder: NotificationCompat.Builder? = null

    private suspend fun notificationBuilder(): NotificationCompat.Builder {
        if (cachedBuilder == null) {
            cachedBuilder = createFastCatNotificationBuilder().await()
        }
        return cachedBuilder!!
    }

    @SuppressLint("ForegroundServiceType")
    override suspend fun startForeground(params: StartForegroundParams, clockFormat: String?) {
        startForeground(trafficNotification(notificationBuilder(), params, clockFormat))
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        GlobalState.getCurrentVPNPlugin()?.requestGc()
    }


    private val binder = LocalBinder()

    inner class LocalBinder : Binder() {
        fun getService(): FastCatService = this@FastCatService
    }

    override fun onBind(intent: Intent): IBinder {
        return binder
    }

    override fun onUnbind(intent: Intent?): Boolean {
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        stop()
        super.onDestroy()
    }
}
