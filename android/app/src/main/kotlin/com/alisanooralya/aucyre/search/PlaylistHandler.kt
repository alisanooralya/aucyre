package com.alisanooralya.aucyre.search

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.schabi.newpipe.extractor.InfoItem
import org.schabi.newpipe.extractor.Page
import org.schabi.newpipe.extractor.ServiceList
import org.schabi.newpipe.extractor.exceptions.ReCaptchaException
import org.schabi.newpipe.extractor.playlist.PlaylistInfo
import java.io.IOException

class PlaylistHandler(private val channel: MethodChannel) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPlaylistInfo" -> {
                val url = requireUrl(call, result) ?: return
                run(result) { fetchInfo(url) }
            }

            "getPlaylistVideos" -> {
                val url = requireUrl(call, result) ?: return

                @Suppress("UNCHECKED_CAST")
                val token = call.argument<Map<String, Any?>>("nextPage")
                run(result) { fetchVideos(url, token) }
            }

            else -> result.notImplemented()
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    private fun requireUrl(call: MethodCall, result: MethodChannel.Result): String? {
        val url = call.argument<String>("url")?.trim().orEmpty()
        if (url.isEmpty()) {
            result.error("INVALID_ARGUMENT", "url must not be empty", null)
            return null
        }
        return url
    }

    private fun run(result: MethodChannel.Result, block: () -> Map<String, Any?>) {
        scope.launch {
            try {
                val payload = withContext(Dispatchers.IO) { block() }
                withContext(Dispatchers.Main) { result.success(payload) }
            } catch (e: ReCaptchaException) {
                withContext(Dispatchers.Main) {
                    result.error("CAPTCHA", e.message ?: "CAPTCHA required", e.url)
                }
            } catch (e: IOException) {
                withContext(Dispatchers.Main) {
                    result.error("NETWORK_ERROR", e.message ?: "Network error", null)
                }
            } catch (e: Exception) {
                val message = listOfNotNull(e::class.simpleName, e.message)
                    .joinToString(": ")
                    .ifEmpty { "Extraction failed" }
                withContext(Dispatchers.Main) {
                    result.error("EXTRACTION_ERROR", message, e.stackTraceToString())
                }
            }
        }
    }

    private fun fetchInfo(url: String): Map<String, Any?> {
        ExtractorBridge.init()
        val info = PlaylistInfo.getInfo(ServiceList.YouTube, url)

        return mapOf(
            "name" to info.name,
            "thumbnail" to info.thumbnails.firstOrNull()?.url,
            "banner" to info.banners.firstOrNull()?.url,
            "uploader" to info.uploaderName,
            "uploaderUrl" to info.uploaderUrl,
            "uploaderAvatar" to info.uploaderAvatars.firstOrNull()?.url,
            "videoCount" to info.streamCount,
            "description" to info.description?.content?.takeIf { it.isNotEmpty() },
            "url" to info.url,
            "items" to videoItems(info.relatedItems),
            "nextPage" to info.nextPage?.let { PageToken.toMap(it) },
        )
    }

    private fun fetchVideos(url: String, token: Map<String, Any?>?): Map<String, Any?> {
        ExtractorBridge.init()
        val service = ServiceList.YouTube

        val page = if (token == null) {
            val info = PlaylistInfo.getInfo(service, url)
            PlaylistPage(info.relatedItems, info.nextPage)
        } else {
            val next = PlaylistInfo.getMoreItems(service, url, PageToken.fromMap(token))
            PlaylistPage(next.items, next.nextPage)
        }

        return mapOf(
            "items" to videoItems(page.items),
            "nextPage" to page.nextPage?.let { PageToken.toMap(it) },
        )
    }

    private fun videoItems(items: List<InfoItem>): List<Map<String, Any?>> =
        items.mapNotNull { InfoItemMapper.toPayload(it) }.filter { it["type"] == "video" }

    private data class PlaylistPage(
        val items: List<InfoItem>,
        val nextPage: Page?,
    )
}
