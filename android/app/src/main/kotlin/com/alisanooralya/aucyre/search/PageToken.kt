package com.alisanooralya.aucyre.search

import org.schabi.newpipe.extractor.Page

object PageToken {
    fun toMap(page: Page): Map<String, Any?> = mapOf(
        "url" to page.url,
        "id" to page.id,
        "ids" to page.ids,
        "cookies" to page.cookies,
    )

    fun fromMap(map: Map<String, Any?>): Page {
        val url = map["url"] as? String
        val id = map["id"] as? String

        @Suppress("UNCHECKED_CAST")
        val ids = map["ids"] as? List<String>

        @Suppress("UNCHECKED_CAST")
        val cookies = map["cookies"] as? Map<String, String>

        return if (!url.isNullOrEmpty()) {
            Page(url, id, ids, cookies, null)
        } else if (!ids.isNullOrEmpty()) {
            Page(ids, cookies)
        } else {
            throw IllegalArgumentException("Invalid nextPage token")
        }
    }
}
