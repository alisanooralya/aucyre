package com.alisanooralya.aucyre

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import com.alisanooralya.aucyre.search.ChannelHandler
import com.alisanooralya.aucyre.search.PlaylistHandler
import com.alisanooralya.aucyre.search.SearchHandler
import com.alisanooralya.aucyre.search.StreamInfoHandler
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity membagikan FlutterEngine yang sama ke foreground
// service, sehingga kontrol notifikasi memakai state pemutar yang sama.
// Handler MethodChannel sengaja tidak di-dispose di onDestroy: engine tetap
// hidup saat Activity ditutup selama audio diputar di background.
class MainActivity : AudioServiceActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED
        ) {
            // Tanpa izin ini notifikasi media disembunyikan di Android 13+.
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.alisanooralya.aucyre/search",
        )
        val search = SearchHandler(channel)
        val stream = StreamInfoHandler(channel)
        val channelInfo = ChannelHandler(channel)
        val playlist = PlaylistHandler(channel)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "search" -> search.handle(call, result)
                "getStreamInfo" -> stream.handle(call, result)
                "getChannelInfo", "getChannelVideos" -> channelInfo.handle(call, result)
                "getPlaylistInfo", "getPlaylistVideos" -> playlist.handle(call, result)
                else -> result.notImplemented()
            }
        }
    }
}
