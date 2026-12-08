package com.fastcat.app.services

import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import androidx.core.content.ContextCompat
import androidx.annotation.RequiresApi
import androidx.lifecycle.Observer
import com.fastcat.app.GlobalState
import com.fastcat.app.RunState
import com.fastcat.app.MainActivity
import com.fastcat.app.extensions.wrapAction
import com.fastcat.app.TempActivity


@RequiresApi(Build.VERSION_CODES.N)
class FastCatTileService : TileService() {

    private val observer = Observer<RunState> { runState ->
        updateTile(runState)
    }

    private fun updateTile(runState: RunState) {
        if (qsTile != null) {
            qsTile.state = when (runState) {
                RunState.START -> Tile.STATE_ACTIVE
                RunState.PENDING -> return
                RunState.STOP -> Tile.STATE_INACTIVE
            }
            qsTile.updateTile()
        }
    }

    override fun onStartListening() {
        super.onStartListening()
        GlobalState.syncStatus()
        GlobalState.runState.value?.let { updateTile(it) }
        GlobalState.runState.observeForever(observer)
    }

    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun activityTransfer(requiresPermission: Boolean) {
        val intent = if (requiresPermission) Intent(this, MainActivity::class.java)
        else Intent(this, TempActivity::class.java).setAction(wrapAction("START"))
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_MULTIPLE_TASK)
        val pendingIntent = if (Build.VERSION.SDK_INT >= 31) {
            PendingIntent.getActivity(
                this,
                if (requiresPermission) 1 else 0,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        } else {
            PendingIntent.getActivity(
                this,
                if (requiresPermission) 1 else 0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT
            )
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(pendingIntent)
        } else {
            startActivityAndCollapse(intent)
        }
    }

    override fun onClick() {
        super.onClick()
        val toggle = Runnable {
            when (GlobalState.runState.value) {
                RunState.START -> GlobalState.handleStop()
                RunState.STOP -> {
                    if (VpnService.prepare(this) != null) {
                        activityTransfer(true)
                    } else if (GlobalState.flutterEngine != null) {
                        GlobalState.handleStart()
                    } else {
                        GlobalState.runState.value = RunState.PENDING
                        try {
                            ContextCompat.startForegroundService(
                                this,
                                Intent(this, FastCatVpnService::class.java)
                                    .setAction(FastCatVpnService.ACTION_QUICK_CONNECT),
                            )
                        } catch (error: Exception) {
                            GlobalState.runState.value = RunState.STOP
                            activityTransfer(true)
                        }
                    }
                }
                else -> Unit
            }
        }
        if (isLocked) unlockAndRun(toggle) else toggle.run()
    }

    override fun onStopListening() {
        GlobalState.runState.removeObserver(observer)
        super.onStopListening()
    }
}
