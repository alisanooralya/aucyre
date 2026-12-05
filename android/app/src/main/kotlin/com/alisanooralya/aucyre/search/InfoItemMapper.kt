package com.alisanooralya.aucyre.search

import org.schabi.newpipe.extractor.InfoItem
import org.schabi.newpipe.extractor.channel.ChannelInfoItem
import org.schabi.newpipe.extractor.playlist.PlaylistInfoItem
import org.schabi.newpipe.extractor.stream.StreamInfoItem

object InfoItemMapper {
    fun toPayload(item: InfoItem): Map<String, Any?>? {
        val thumbnail = item.thumbnails.firstOrNull()?.url.orEmpty()

        return when (item) {
            is StreamInfoItem -> mapOf(
                "type" to "video",
                "url" to item.url,
                "title" to item.name,
                "uploader" to item.uploaderName.orEmpty(),
                "uploaderUrl" to item.uploaderUrl.orEmpty(),
                "thumbnail" to thumbnail,
                "duration" to item.duration,
                "views" to item.viewCount,
                "uploaded" to item.textualUploadDate.orEmpty(),
            )

            is ChannelInfoItem -> mapOf(
                "type" to "channel",
                "url" to item.url,
                "name" to item.name,
                "thumbnail" to thumbnail,
                "subscribers" to item.subscriberCount,
                "description" to item.description.orEmpty(),
            )

            is PlaylistInfoItem -> mapOf(
                "type" to "playlist",
                "url" to item.url,
                "title" to item.name,
                "uploader" to item.uploaderName.orEmpty(),
                "thumbnail" to thumbnail,
                "videoCount" to item.streamCount,
            )

            else -> null
        }
    }
}
