import java.io.File

fun main() {
    val startTime = System.currentTimeMillis()

    val inputPath = "input.txt"
    val outputPath = "output.txt"
    val metricsPath = "metrics.txt"

    // Create test file if it doesn't exist
    val inputFile = File(inputPath)
    if (!inputFile.exists()) {
        inputFile.writeText((1..100_000).joinToString("\n"))
    }

    // Read and process file
    var total = 0.0
    var lineCount = 0

    inputFile.forEachLine { line ->
        val num = line.toDoubleOrNull()
        if (num != null) {
            total += num
            lineCount++
        }
    }

    val endTime = System.currentTimeMillis()
    val elapsed = endTime - startTime

    // Write result
    File(outputPath).writeText("Sum: %.2f\nLines processed: $lineCount".format(total))

    // Write metrics
    val metrics = """
        File I/O Benchmark - Kotlin
        ===========================
        Execution time: $elapsed ms
        Lines processed: $lineCount
        Total sum: %.2f
    """.trimIndent().format(total)

    File(metricsPath).writeText(metrics)

    println("Kotlin file I/O completed in $elapsed ms")
}