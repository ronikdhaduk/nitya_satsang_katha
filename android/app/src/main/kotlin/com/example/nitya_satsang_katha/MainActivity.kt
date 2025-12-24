package com.example.nitya_satsang_katha

import android.content.Context
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.max
import kotlin.math.min

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.nitya_satsang_katha/highlight"
    private val PREFS_NAME = "highlight_prefs"

    // Store highlights and underlines per document
    private var highlightRanges: MutableList<List<Any>> = mutableListOf()
    private var underlineRanges: MutableList<List<Any>> = mutableListOf()
    private var currentDocumentKey: String = ""

    private fun getIntArg(args: Map<String, Any>?, key: String): Int? {
        val value = args?.get(key)
        return when (value) {
            is Int -> value
            is Long -> value.toInt()
            else -> null
        }
    }

    private fun getStringArg(args: Map<String, Any>?, key: String): String? {
        return args?.get(key) as? String
    }

    private fun getBooleanArg(args: Map<String, Any>?, key: String): Boolean? {
        return args?.get(key) as? Boolean
    }

    // ==================== CLEANUP METHODS ====================

    /**
     * Clear ALL highlights and underlines for ALL documents
     * This will remove all stored data completely
     */
    private fun clearAllData() {
        try {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val editor = prefs.edit()

            // Get all keys from shared preferences
            val allEntries = prefs.all
            val keysToRemove = mutableListOf<String>()

            // Find all highlight and underline keys
            for ((key, _) in allEntries) {
                if (key.startsWith("highlights_") || key.startsWith("underlines_")) {
                    keysToRemove.add(key)
                }
            }

            // Remove all found keys
            for (key in keysToRemove) {
                editor.remove(key)
            }

            editor.apply()

            // Clear in-memory data
            highlightRanges.clear()
            underlineRanges.clear()
            currentDocumentKey = ""

            log("✅ Cleared ALL highlights and underlines data")

        } catch (e: Exception) {
            log("❌ Error clearing all data: ${e.message}")
        }
    }

    /**
     * Clear highlights and underlines for a specific document
     */
    private fun clearDocumentData(documentKey: String): Boolean {
        return try {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val editor = prefs.edit()

            // Remove both highlight and underline data for this document
            editor.remove("highlights_$documentKey")
            editor.remove("underlines_$documentKey")
            editor.apply()

            // Clear in-memory data if it's the current document
            if (currentDocumentKey == documentKey) {
                highlightRanges.clear()
                underlineRanges.clear()
            }

            log("✅ Cleared data for document: $documentKey")
            true

        } catch (e: Exception) {
            log("❌ Error clearing document data: ${e.message}")
            false
        }
    }

    /**
     * Clear only highlights for a specific document
     */
    private fun clearHighlightsForDocument(documentKey: String): Boolean {
        return try {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val editor = prefs.edit()

            editor.remove("highlights_$documentKey")
            editor.apply()

            // Clear in-memory highlights if it's the current document
            if (currentDocumentKey == documentKey) {
                highlightRanges.clear()
            }

            log("✅ Cleared highlights for document: $documentKey")
            true

        } catch (e: Exception) {
            log("❌ Error clearing highlights: ${e.message}")
            false
        }
    }

    /**
     * Clear only underlines for a specific document
     */
    private fun clearUnderlinesForDocument(documentKey: String): Boolean {
        return try {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val editor = prefs.edit()

            editor.remove("underlines_$documentKey")
            editor.apply()

            // Clear in-memory underlines if it's the current document
            if (currentDocumentKey == documentKey) {
                underlineRanges.clear()
            }

            log("✅ Cleared underlines for document: $documentKey")
            true

        } catch (e: Exception) {
            log("❌ Error clearing underlines: ${e.message}")
            false
        }
    }

    /**
     * Get list of all documents that have highlight/underline data
     */
    private fun getAllDocumentKeys(): List<String> {
        return try {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val allEntries = prefs.all
            val documentKeys = mutableSetOf<String>()

            for ((key, _) in allEntries) {
                when {
                    key.startsWith("highlights_") -> {
                        documentKeys.add(key.removePrefix("highlights_"))
                    }
                    key.startsWith("underlines_") -> {
                        documentKeys.add(key.removePrefix("underlines_"))
                    }
                }
            }

            documentKeys.toList()

        } catch (e: Exception) {
            log("❌ Error getting document keys: ${e.message}")
            emptyList()
        }
    }

    /**
     * Get statistics about stored data
     */
    private fun getDataStatistics(): Map<String, Any> {
        return try {
            val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val allEntries = prefs.all

            var totalHighlights = 0
            var totalUnderlines = 0
            var totalDocuments = 0
            val documentKeys = mutableSetOf<String>()

            for ((key, value) in allEntries) {
                when {
                    key.startsWith("highlights_") -> {
                        val docKey = key.removePrefix("highlights_")
                        documentKeys.add(docKey)

                        if (value is String && value.isNotEmpty()) {
                            val ranges = value.split(";")
                            totalHighlights += ranges.count { it.isNotEmpty() }
                        }
                    }
                    key.startsWith("underlines_") -> {
                        val docKey = key.removePrefix("underlines_")
                        documentKeys.add(docKey)

                        if (value is String && value.isNotEmpty()) {
                            val ranges = value.split(";")
                            totalUnderlines += ranges.count { it.isNotEmpty() }
                        }
                    }
                }
            }

            totalDocuments = documentKeys.size

            mapOf(
                "totalDocuments" to totalDocuments,
                "totalHighlights" to totalHighlights,
                "totalUnderlines" to totalUnderlines,
                "documentKeys" to documentKeys.toList()
            )

        } catch (e: Exception) {
            log("❌ Error getting statistics: ${e.message}")
            mapOf(
                "totalDocuments" to 0,
                "totalHighlights" to 0,
                "totalUnderlines" to 0,
                "documentKeys" to emptyList<String>()
            )
        }
    }

    // ==================== HIGHLIGHT METHODS ====================

    private fun saveHighlights(documentKey: String) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()

        // Convert highlights to string format: "start,end,color;start,end,color;..."
        val highlightString = highlightRanges.joinToString(";") { range ->
            "${range[0]},${range[1]},${range[2]}"
        }

        editor.putString("highlights_$documentKey", highlightString)
        editor.apply()
    }

    private fun getHighlightsForDocument(documentKey: String): List<List<Any>> {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val highlightString = prefs.getString("highlights_$documentKey", "") ?: ""

        val highlights = mutableListOf<List<Any>>()

        if (highlightString.isNotEmpty()) {
            val ranges = highlightString.split(";")
            for (range in ranges) {
                if (range.isNotEmpty()) {
                    val parts = range.split(",")
                    if (parts.size == 3) {
                        try {
                            highlights.add(
                                listOf(
                                    parts[0].toInt(),
                                    parts[1].toInt(),
                                    parts[2].toInt()
                                )
                            )
                        } catch (e: Exception) {
                            // Skip invalid entries
                        }
                    }
                }
            }
        }

        return highlights
    }

    private fun removeHighlight(start: Int, end: Int, documentKey: String): List<List<Any>> {
        val highlights = getHighlightsForDocument(documentKey).toMutableList()

        val updatedHighlights = highlights.filter { range ->
            val rangeStart = range[0] as Int
            val rangeEnd = range[1] as Int
            rangeEnd <= start || rangeStart >= end
        }

        highlightRanges = updatedHighlights.toMutableList()
        saveHighlights(documentKey)

        return updatedHighlights
    }

    private fun loadHighlights(documentKey: String) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val highlightString = prefs.getString("highlights_$documentKey", "") ?: ""

        highlightRanges.clear()

        if (highlightString.isNotEmpty()) {
            val ranges = highlightString.split(";")
            for (range in ranges) {
                if (range.isNotEmpty()) {
                    val parts = range.split(",")
                    if (parts.size == 3) {
                        try {
                            highlightRanges.add(
                                listOf(
                                    parts[0].toInt(),
                                    parts[1].toInt(),
                                    parts[2].toInt()
                                )
                            )
                        } catch (e: Exception) {
                            // Skip invalid entries
                        }
                    }
                }
            }
        }
    }

    private fun processNewHighlight(newStart: Int, newEnd: Int, newColor: Int) {
        val tempRanges = mutableListOf<List<Any>>()

        for (range in highlightRanges) {
            val currentStart = range[0] as Int
            val currentEnd = range[1] as Int
            val currentColor = range[2] as Int

            val overlapStart = max(currentStart, newStart)
            val overlapEnd = min(currentEnd, newEnd)
            val hasOverlap = overlapStart < overlapEnd

            if (!hasOverlap) {
                tempRanges.add(range)
            } else {
                if (currentColor == newColor) {
                    continue
                } else {
                    if (currentStart < newStart) {
                        tempRanges.add(listOf(currentStart, newStart, currentColor))
                    }
                    if (currentEnd > newEnd) {
                        tempRanges.add(listOf(newEnd, currentEnd, currentColor))
                    }
                }
            }
        }

        tempRanges.add(listOf(newStart, newEnd, newColor))
        tempRanges.sortBy { it[0] as Int }

        val finalRanges = mutableListOf<List<Any>>()

        if (tempRanges.isNotEmpty()) {
            var currentRange = tempRanges[0].toMutableList()

            for (i in 1 until tempRanges.size) {
                val nextRange = tempRanges[i]

                if (currentRange[2] == nextRange[2] && (nextRange[0] as Int) <= (currentRange[1] as Int)) {
                    currentRange[1] = max(currentRange[1] as Int, nextRange[1] as Int)
                } else {
                    finalRanges.add(currentRange.toList())
                    currentRange = nextRange.toMutableList()
                }
            }
            finalRanges.add(currentRange.toList())
        }

        highlightRanges = finalRanges.toMutableList()
    }

    // ==================== UNDERLINE METHODS ====================

    private fun saveUnderlines(documentKey: String) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()

        // Convert underlines to string format: "start,end,color,style;start,end,color,style;..."
        val underlineString = underlineRanges.joinToString(";") { range ->
            "${range[0]},${range[1]},${range[2]},${range[3]}"
        }

        editor.putString("underlines_$documentKey", underlineString)
        editor.apply()
    }

    private fun getUnderlinesForDocument(documentKey: String): List<List<Any>> {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val underlineString = prefs.getString("underlines_$documentKey", "") ?: ""

        val underlines = mutableListOf<List<Any>>()

        if (underlineString.isNotEmpty()) {
            val ranges = underlineString.split(";")
            for (range in ranges) {
                if (range.isNotEmpty()) {
                    val parts = range.split(",")
                    if (parts.size == 4) {
                        try {
                            underlines.add(
                                listOf(
                                    parts[0].toInt(),
                                    parts[1].toInt(),
                                    parts[2].toInt(),
                                    parts[3] // style as string
                                )
                            )
                        } catch (e: Exception) {
                            // Skip invalid entries
                        }
                    }
                }
            }
        }

        return underlines
    }

    private fun removeUnderline(start: Int, end: Int, documentKey: String): List<List<Any>> {
        val underlines = getUnderlinesForDocument(documentKey).toMutableList()

        val updatedUnderlines = underlines.filter { range ->
            val rangeStart = range[0] as Int
            val rangeEnd = range[1] as Int
            rangeEnd <= start || rangeStart >= end
        }

        underlineRanges = updatedUnderlines.toMutableList()
        saveUnderlines(documentKey)

        return updatedUnderlines
    }

    private fun loadUnderlines(documentKey: String) {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val underlineString = prefs.getString("underlines_$documentKey", "") ?: ""

        underlineRanges.clear()

        if (underlineString.isNotEmpty()) {
            val ranges = underlineString.split(";")
            for (range in ranges) {
                if (range.isNotEmpty()) {
                    val parts = range.split(",")
                    if (parts.size == 4) {
                        try {
                            underlineRanges.add(
                                listOf(
                                    parts[0].toInt(),
                                    parts[1].toInt(),
                                    parts[2].toInt(),
                                    parts[3] // style as string
                                )
                            )
                        } catch (e: Exception) {
                            // Skip invalid entries
                        }
                    }
                }
            }
        }
    }

    private fun processNewUnderline(newStart: Int, newEnd: Int, newColor: Int, newStyle: String) {
        val tempRanges = mutableListOf<List<Any>>()

        for (range in underlineRanges) {
            val currentStart = range[0] as Int
            val currentEnd = range[1] as Int
            val currentColor = range[2] as Int
            val currentStyle = range[3] as String

            val overlapStart = max(currentStart, newStart)
            val overlapEnd = min(currentEnd, newEnd)
            val hasOverlap = overlapStart < overlapEnd

            if (!hasOverlap) {
                tempRanges.add(range)
            } else {
                if (currentColor == newColor && currentStyle == newStyle) {
                    continue
                } else {
                    if (currentStart < newStart) {
                        tempRanges.add(listOf(currentStart, newStart, currentColor, currentStyle))
                    }
                    if (currentEnd > newEnd) {
                        tempRanges.add(listOf(newEnd, currentEnd, currentColor, currentStyle))
                    }
                }
            }
        }

        tempRanges.add(listOf(newStart, newEnd, newColor, newStyle))
        tempRanges.sortBy { it[0] as Int }

        val finalRanges = mutableListOf<List<Any>>()

        if (tempRanges.isNotEmpty()) {
            var currentRange = tempRanges[0].toMutableList()

            for (i in 1 until tempRanges.size) {
                val nextRange = tempRanges[i]

                if (currentRange[2] == nextRange[2] &&
                    currentRange[3] == nextRange[3] &&
                    (nextRange[0] as Int) <= (currentRange[1] as Int)) {
                    currentRange[1] = max(currentRange[1] as Int, nextRange[1] as Int)
                } else {
                    finalRanges.add(currentRange.toList())
                    currentRange = nextRange.toMutableList()
                }
            }
            finalRanges.add(currentRange.toList())
        }

        underlineRanges = finalRanges.toMutableList()
    }

    // Helper logging function
    private fun log(message: String) {
        android.util.Log.d("MainActivity", message)
    }

    // ==================== FLUTTER METHOD CHANNEL ====================

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call, result ->

            val args = call.arguments as? Map<String, Any>

            when (call.method) {
                "setDocumentKey" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: "default"
                        currentDocumentKey = documentKey
                        loadHighlights(documentKey)
                        loadUnderlines(documentKey)
                        result.success(highlightRanges)
                    } catch (e: Exception) {
                        result.error("SET_KEY_ERROR", "Failed to set document key: ${e.message}", null)
                    }
                }

                "applyHighlight" -> {
                    try {
                        val start = getIntArg(args, "start")!!
                        val end = getIntArg(args, "end")!!
                        val bgColorInt = getIntArg(args, "bgColor")!!
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        if (documentKey != currentDocumentKey) {
                            currentDocumentKey = documentKey
                            loadHighlights(documentKey)
                        }

                        processNewHighlight(start, end, bgColorInt)
                        saveHighlights(documentKey)

                        result.success(highlightRanges)

                    } catch (e: Exception) {
                        result.error("HIGHLIGHT_ERROR", "Failed to apply highlight: ${e.message}", e.toString())
                    }
                }

                "applyUnderline" -> {
                    try {
                        val start = getIntArg(args, "start")!!
                        val end = getIntArg(args, "end")!!
                        val colorInt = getIntArg(args, "color")!!
                        val style = getStringArg(args, "style") ?: "solid"
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        if (documentKey != currentDocumentKey) {
                            currentDocumentKey = documentKey
                            loadUnderlines(documentKey)
                        }

                        processNewUnderline(start, end, colorInt, style)
                        saveUnderlines(documentKey)

                        result.success(underlineRanges)

                    } catch (e: Exception) {
                        result.error("UNDERLINE_ERROR", "Failed to apply underline: ${e.message}", e.toString())
                    }
                }

                "resetHighlights" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        if (documentKey != currentDocumentKey) {
                            currentDocumentKey = documentKey
                        }

                        highlightRanges.clear()
                        saveHighlights(documentKey)
                        result.success(highlightRanges)
                    } catch (e: Exception) {
                        result.error("RESET_ERROR", "Failed to reset highlights: ${e.message}", null)
                    }
                }

                "resetUnderlines" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        if (documentKey != currentDocumentKey) {
                            currentDocumentKey = documentKey
                        }

                        underlineRanges.clear()
                        saveUnderlines(documentKey)
                        result.success(underlineRanges)
                    } catch (e: Exception) {
                        result.error("RESET_ERROR", "Failed to reset underlines: ${e.message}", null)
                    }
                }

                "removeHighlight" -> {
                    try {
                        val start = getIntArg(args, "start") ?: 0
                        val end = getIntArg(args, "end") ?: 0
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        val updatedHighlights = removeHighlight(start, end, documentKey)
                        result.success(updatedHighlights)
                    } catch (e: Exception) {
                        result.error("REMOVE_ERROR", "Failed to remove highlight: ${e.message}", null)
                    }
                }

                "removeUnderline" -> {
                    try {
                        val start = getIntArg(args, "start") ?: 0
                        val end = getIntArg(args, "end") ?: 0
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        val updatedUnderlines = removeUnderline(start, end, documentKey)
                        result.success(updatedUnderlines)
                    } catch (e: Exception) {
                        result.error("REMOVE_ERROR", "Failed to remove underline: ${e.message}", null)
                    }
                }

                "getHighlights" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        if (documentKey != currentDocumentKey) {
                            currentDocumentKey = documentKey
                            loadHighlights(documentKey)
                        }

                        result.success(highlightRanges)
                    } catch (e: Exception) {
                        result.error("GET_ERROR", "Failed to get highlights: ${e.message}", null)
                    }
                }

                "getUnderlines" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey

                        if (documentKey != currentDocumentKey) {
                            currentDocumentKey = documentKey
                            loadUnderlines(documentKey)
                        }

                        result.success(underlineRanges)
                    } catch (e: Exception) {
                        result.error("GET_ERROR", "Failed to get underlines: ${e.message}", null)
                    }
                }

                // ==================== NEW CLEANUP METHODS ====================

                "clearAllData" -> {
                    try {
                        clearAllData()
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("CLEAR_ERROR", "Failed to clear all data: ${e.message}", null)
                    }
                }

                "clearDocumentData" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey
                        val success = clearDocumentData(documentKey)
                        result.success(success)
                    } catch (e: Exception) {
                        result.error("CLEAR_ERROR", "Failed to clear document data: ${e.message}", null)
                    }
                }

                "clearHighlightsForDocument" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey
                        val success = clearHighlightsForDocument(documentKey)
                        result.success(success)
                    } catch (e: Exception) {
                        result.error("CLEAR_ERROR", "Failed to clear highlights: ${e.message}", null)
                    }
                }

                "clearUnderlinesForDocument" -> {
                    try {
                        val documentKey = getStringArg(args, "documentKey") ?: currentDocumentKey
                        val success = clearUnderlinesForDocument(documentKey)
                        result.success(success)
                    } catch (e: Exception) {
                        result.error("CLEAR_ERROR", "Failed to clear underlines: ${e.message}", null)
                    }
                }

                "getAllDocumentKeys" -> {
                    try {
                        val documentKeys = getAllDocumentKeys()
                        result.success(documentKeys)
                    } catch (e: Exception) {
                        result.error("GET_ERROR", "Failed to get document keys: ${e.message}", null)
                    }
                }

                "getDataStatistics" -> {
                    try {
                        val statistics = getDataStatistics()
                        result.success(statistics)
                    } catch (e: Exception) {
                        result.error("STATS_ERROR", "Failed to get statistics: ${e.message}", null)
                    }
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}