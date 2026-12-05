package com.alisanooralya.aucyre

import com.alisanooralya.aucyre.search.SearchHandler
import com.alisanooralya.aucyre.search.StreamInfoHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var searchHandler: SearchHandler? = null
    private var streamHandler: StreamInfoHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.alisanooralya.aucyre/search",
        )
        val search = SearchHandler(channel)
        val stream = StreamInfoHandler(channel)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "search" -> search.handle(call, result)
                "getStreamInfo" -> stream.handle(call, result)
                else -> result.notImplemented()
            }
        }
        searchHandler = search
        streamHandler = stream
    }

    override fun onDestroy() {
        searchHandler?.dispose()
        streamHandler?.dispose()
        searchHandler = null
        streamHandler = null
        super.onDestroy()
    }
}
