package com.alisanooralya.aucyre

import com.alisanooralya.aucyre.search.SearchHandler
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var searchHandler: SearchHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.alisanooralya.aucyre/search",
        )
        val handler = SearchHandler(channel)
        channel.setMethodCallHandler { call, result -> handler.handle(call, result) }
        searchHandler = handler
    }

    override fun onDestroy() {
        searchHandler?.dispose()
        searchHandler = null
        super.onDestroy()
    }
}
