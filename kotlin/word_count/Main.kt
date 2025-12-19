import java.io.File

fun main() {
    val startTime = System.currentTimeMillis()

    val inputPath = "input.txt"
    val outputPath = "output.txt"
    val metricsPath = "metrics.txt"

    // Create sample text if needed
    val inputFile = File(inputPath)
    if (!inputFile.exists()) {
        val sampleText = """
            Lorem ipsum dolor sit amet, consectetur adipiscing elit.
            Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
            Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.
            Duis aute irure dolor in reprehenderit in voluptate velit esse.
            Excepteur sint occaecat cupidatat non proident, sunt in culpa.
            The quick brown fox jumps over the lazy dog.
            This is a test of the word frequency counter.
            Kotlin is a cross-platform, statically typed, general-purpose programming language.
            Kotlin is designed to interoperate fully with Java.
            The JVM version of Kotlin's standard library depends on the Java Class Library.
        """.trimIndent()

        inputFile.writeText(sampleText.repeat(1000))
    }

    // Read and process file efficiently
    val wordCounts = mutableMapOf<String, Int>()

    inputFile.bufferedReader().use { reader ->
        reader.lineSequence()
            .flatMap { it.lowercase().split(Regex("\\W+")) }
            .filter { it.isNotBlank() }
            .forEach { word ->
                wordCounts[word] = wordCounts.getOrDefault(word, 0) + 1
            }
    }

    // Get top 10 words
    val topWords = wordCounts.entries
        .sortedByDescending { it.value }
        .take(10)

    // Write results
    val output = buildString {
        appendLine("Top 10 Most Frequent Words:\n")
        topWords.forEachIndexed { index, (word, count) ->
            appendLine("${index + 1}. $word: $count")
        }
    }

    File(outputPath).writeText(output)

    val endTime = System.currentTimeMillis()
    val elapsed = endTime - startTime

    // Write metrics
    val metrics = """
        Word Frequency Benchmark - Kotlin
        =================================
        Execution time: $elapsed ms
        Total unique words: ${wordCounts.size}
        Total words: ${wordCounts.values.sum()}
        Most frequent word: '${topWords.firstOrNull()?.key ?: "N/A"}' (${topWords.firstOrNull()?.value ?: 0} times)
    """.trimIndent()

    File(metricsPath).writeText(metrics)

    println("Kotlin word count completed in $elapsed ms")
}