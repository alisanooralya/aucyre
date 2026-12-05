package com.alisanooralya.aucyre.search

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.schabi.newpipe.extractor.ServiceList
import org.schabi.newpipe.extractor.stream.Stream
import org.schabi.newpipe.extractor.exceptions.ReCaptchaException
import org.schabi.newpipe.extractor.stream.AudioStream
import org.schabi.newpipe.extractor.stream.DeliveryMethod
import org.schabi.newpipe.extractor.stream.StreamInfo
import org.schabi.newpipe.extractor.stream.VideoStream
import java.io.IOException

class StreamInfoHandler(private val channel: MethodChannel) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "getStreamInfo") {
            result.notImplemented()
            return
        }

        val url = call.argument<String>("url")?.trim().orEmpty()
        if (url.isEmpty()) {
            result.error("INVALID_ARGUMENT", "url must not be empty", null)
            return
        }

        scope.launch {
            try {
                val payload = withContext(Dispatchers.IO) { fetch(url) }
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

    private fun fetch(url: String): Map<String, Any?> {
        ExtractorBridge.init()
        val info = StreamInfo.getInfo(ServiceList.YouTube, url)

        return mapOf(
            "metadata" to mapOf(
                "title" to info.name,
                "uploader" to info.uploaderName.orEmpty(),
                "uploaderUrl" to info.uploaderUrl.orEmpty(),
                "duration" to info.duration,
                "views" to info.viewCount,
                "thumbnail" to info.thumbnails.firstOrNull()?.url.orEmpty(),
                "description" to info.description.content,
                "uploadDate" to info.textualUploadDate,
                "likeCount" to info.likeCount.takeIf { it >= 0 },
                "category" to info.category.takeIf { it.isNotEmpty() },
                "tags" to info.tags,
                "uploaderAvatar" to info.uploaderAvatars.firstOrNull()?.url,
                "uploaderSubscribers" to info.uploaderSubscriberCount.takeIf { it >= 0 },
                "uploaderVerified" to info.isUploaderVerified,
            ),
            "relatedItems" to info.relatedItems.mapNotNull { InfoItemMapper.toPayload(it) },
            "videoStreams" to info.videoStreams.filter { it.isDirectUrl() }.map { it.toPayload() },
            "videoOnlyStreams" to info.videoOnlyStreams
                .filter { it.isDirectUrl() }
                .map { it.toPayload() },
            "audioStreams" to info.audioStreams.filter { it.isDirectUrl() }.map { it.toPayload() },
        )
    }

    private fun Stream.isDirectUrl(): Boolean =
        isUrl && deliveryMethod == DeliveryMethod.PROGRESSIVE_HTTP && content.startsWith("http")

    private fun VideoStream.toPayload(): Map<String, Any?> = mapOf(
        "url" to content,
        "resolution" to resolution,
        "format" to format?.name.orEmpty(),
        "codec" to codec.orEmpty(),
        "bitrate" to bitrate,
    )

    private fun AudioStream.toPayload(): Map<String, Any?> = mapOf(
        "url" to content,
        "bitrate" to bitrate,
        "averageBitrate" to averageBitrate,
        "format" to format?.name.orEmpty(),
        "codec" to codec.orEmpty(),
    )
}
