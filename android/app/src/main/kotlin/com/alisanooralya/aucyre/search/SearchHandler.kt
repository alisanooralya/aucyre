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
import org.schabi.newpipe.extractor.NewPipe
import org.schabi.newpipe.extractor.Page
import org.schabi.newpipe.extractor.ServiceList
import org.schabi.newpipe.extractor.channel.ChannelInfoItem
import org.schabi.newpipe.extractor.exceptions.ReCaptchaException
import org.schabi.newpipe.extractor.playlist.PlaylistInfoItem
import org.schabi.newpipe.extractor.search.SearchExtractor
import org.schabi.newpipe.extractor.stream.StreamInfoItem
import java.io.IOException

object ExtractorBridge {
    @Volatile
    private var initialized = false

    @Synchronized
    fun init() {
        if (!initialized) {
            NewPipe.init(OkHttpDownloader())
            initialized = true
        }
    }
}

class SearchHandler(private val channel: MethodChannel) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "search") {
            result.notImplemented()
            return
        }

        val query = call.argument<String>("query")?.trim().orEmpty()
        if (query.isEmpty()) {
            result.error("INVALID_ARGUMENT", "query must not be empty", null)
            return
        }

        @Suppress("UNCHECKED_CAST")
        val token = call.argument<Map<String, Any?>>("nextPage")

        scope.launch {
            try {
                val payload = withContext(Dispatchers.IO) { performSearch(query, token) }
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

    fun dispose() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    private fun performSearch(query: String, token: Map<String, Any?>?): Map<String, Any?> {
        ExtractorBridge.init()
        val extractor: SearchExtractor = ServiceList.YouTube.getSearchExtractor(query)
        val page = if (token == null) {
            // YoutubeSearchExtractor fills initialData in onFetchPage();
            // getInitialPage() would otherwise dereference a null initialData.
            extractor.fetchPage()
            extractor.getInitialPage()
        } else {
            extractor.getPage(token.toPage())
        }

        return mapOf(
            "items" to page.items.mapNotNull { it.toPayload() },
            "nextPage" to page.nextPage?.toToken(),
        )
    }

    private fun InfoItem.toPayload(): Map<String, Any?>? {
        val thumbnail = thumbnails.firstOrNull()?.url.orEmpty()

        return when (this) {
            is StreamInfoItem -> mapOf(
                "type" to "video",
                "url" to url,
                "title" to name,
                "uploader" to uploaderName.orEmpty(),
                "thumbnail" to thumbnail,
                "duration" to duration,
                "views" to viewCount,
                "uploaded" to textualUploadDate.orEmpty(),
            )

            is ChannelInfoItem -> mapOf(
                "type" to "channel",
                "url" to url,
                "name" to name,
                "thumbnail" to thumbnail,
                "subscribers" to subscriberCount,
                "description" to description.orEmpty(),
            )

            is PlaylistInfoItem -> mapOf(
                "type" to "playlist",
                "url" to url,
                "title" to name,
                "uploader" to uploaderName.orEmpty(),
                "thumbnail" to thumbnail,
                "videoCount" to streamCount,
            )

            else -> null
        }
    }

    private fun Page.toToken(): Map<String, Any?> = mapOf(
        "url" to url,
        "id" to id,
        "ids" to ids,
        "cookies" to cookies,
    )

    private fun Map<String, Any?>.toPage(): Page {
        val url = this["url"] as? String
        val id = this["id"] as? String

        @Suppress("UNCHECKED_CAST")
        val ids = this["ids"] as? List<String>

        @Suppress("UNCHECKED_CAST")
        val cookies = this["cookies"] as? Map<String, String>

        return if (!url.isNullOrEmpty()) {
            Page(url, id, ids, cookies, null)
        } else if (!ids.isNullOrEmpty()) {
            Page(ids, cookies)
        } else {
            throw IllegalArgumentException("Invalid nextPage token")
        }
    }
}
