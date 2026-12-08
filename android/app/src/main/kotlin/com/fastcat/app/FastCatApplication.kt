package com.fastcat.app;

import android.app.Application
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.service.quicksettings.TileService
import com.fastcat.app.services.FastCatTileService

class FastCatApplication : Application() {
    companion object {
        private lateinit var instance: FastCatApplication
        fun getAppContext(): Context {
            return instance.applicationContext
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            var previous: RunState? = null
            GlobalState.runState.observeForever { state ->
                val changed = state != previous
                previous = state
                if (changed && state != RunState.PENDING) {
                    TileService.requestListeningState(this, ComponentName(this, FastCatTileService::class.java))
                }
            }
        }
    }
}
