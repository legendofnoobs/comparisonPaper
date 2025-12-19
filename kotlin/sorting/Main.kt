import kotlin.system.measureTimeMillis
import java.io.File
import kotlin.random.Random

fun getMemoryUsage(): Long {
    val runtime = Runtime.getRuntime()
    return (runtime.totalMemory() - runtime.freeMemory()) / 1024
}

fun main() {
    val memoryBefore = getMemoryUsage()
    var isSorted = false
    var firstElement = 0
    var lastElement = 0

    val elapsed = measureTimeMillis {
        // Generate 1,000,000 random integers
        val numbers = IntArray(1_000_000) {
            Random.nextInt(-1_000_000, 1_000_000)
        }

        // Sort the array
        numbers.sort()

        // Verify sorting
        isSorted = numbers.asSequence().windowed(2).all { (a, b) -> a <= b }
        firstElement = numbers.first()
        lastElement = numbers.last()
    }

    val memoryAfter = getMemoryUsage()

    // Write results after we have all values
    val file = File("results.txt")
    file.writeText("""
        Sorting Benchmark - Kotlin
        =========================
        Execution time: $elapsed ms
        Memory before: $memoryBefore KB
        Memory after: $memoryAfter KB
        Memory diff: ${memoryAfter - memoryBefore} KB
        Array sorted: $isSorted
        First element: $firstElement
        Last element: $lastElement
    """.trimIndent())

    println("Kotlin sorting completed in $elapsed ms")
}