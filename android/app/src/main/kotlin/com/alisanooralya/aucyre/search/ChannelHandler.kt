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
import org.schabi.newpipe.extractor.channel.ChannelInfo
import org.schabi.newpipe.extractor.channel.tabs.ChannelTabInfo
import org.schabi.newpipe.extractor.channel.tabs.ChannelTabs
import org.schabi.newpipe.extractor.exceptions.ReCaptchaException
import java.io.IOException

class ChannelHandler(private val channel: MethodChannel) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getChannelInfo" -> {
                val url = call.argument<String>("url")?.trim().orEmpty()
                if (url.isEmpty()) {
                    result.error("INVALID_ARGUMENT", "url must not be empty", null)
                    return
                }
                run(result) { fetchInfo(url) }
            }

            "getChannelVideos" -> {
                val url = call.argument<String>("url")?.trim().orEmpty()
                if (url.isEmpty()) {
                    result.error("INVALID_ARGUMENT", "url must not be empty", null)
                    return
                }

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
        val info = ChannelInfo.getInfo(ServiceList.YouTube, url)

        return mapOf(
            "name" to info.name,
            "avatar" to info.avatars.firstOrNull()?.url,
            "banner" to info.banners.firstOrNull()?.url,
            "subscribers" to info.subscriberCount.takeIf { it >= 0 },
            "description" to info.description?.takeIf { it.isNotEmpty() },
            "verified" to info.isVerified,
            "url" to info.url,
            "tabs" to info.tabs.mapNotNull { it.contentFilters.firstOrNull() },
        )
    }

    private fun fetchVideos(url: String, token: Map<String, Any?>?): Map<String, Any?> {
        ExtractorBridge.init()
        val service = ServiceList.YouTube
        val info = ChannelInfo.getInfo(service, url)
        val tabHandler = info.tabs.firstOrNull { it.contentFilters.contains(ChannelTabs.VIDEOS) }
            ?: throw IllegalStateException("Channel has no videos tab")

        val page = if (token == null) {
            val tab = ChannelTabInfo.getInfo(service, tabHandler)
            VideoPage(tab.relatedItems, tab.nextPage)
        } else {
            val next = ChannelTabInfo.getMoreItems(service, tabHandler, PageToken.fromMap(token))
            VideoPage(next.items, next.nextPage)
        }

        val items = page.items
            .mapNotNull { InfoItemMapper.toPayload(it) }
            .filter { it["type"] == "video" }

        return mapOf(
            "items" to items,
            "nextPage" to page.nextPage?.let { PageToken.toMap(it) },
        )
    }

    private data class VideoPage(
        val items: List<InfoItem>,
        val nextPage: Page?,
    )
}
