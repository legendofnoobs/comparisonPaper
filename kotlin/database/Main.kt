import java.io.File
import java.sql.DriverManager

fun main() {
    val totalStart = System.currentTimeMillis()
    var insertTime = 0L
    var readTime = 0L
    var deleteTime = 0L
    var recordCount = 0

    try {
        // Load SQLite JDBC driver
        Class.forName("org.sqlite.JDBC")

        // Connect to SQLite database (in-memory for speed)
        val connection = DriverManager.getConnection("jdbc:sqlite::memory:")

        // Create table
        connection.createStatement().execute("""
            CREATE TABLE users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                email TEXT NOT NULL
            )
        """)

        // Insert 10,000 records
        val insertStart = System.currentTimeMillis()
        connection.autoCommit = false
        val insertStmt = connection.prepareStatement(
            "INSERT INTO users (name, email) VALUES (?, ?)"
        )

        for (i in 1..10_000) {
            insertStmt.setString(1, "User $i")
            insertStmt.setString(2, "user$i@example.com")
            insertStmt.addBatch()

            if (i % 1000 == 0) {
                insertStmt.executeBatch()
            }
        }
        insertStmt.executeBatch()
        connection.commit()
        insertStmt.close()
        insertTime = System.currentTimeMillis() - insertStart

        // Read count
        val readStart = System.currentTimeMillis()
        val stmt = connection.createStatement()
        val rs = stmt.executeQuery("SELECT COUNT(*) as count FROM users")
        if (rs.next()) {
            recordCount = rs.getInt("count")
        }
        rs.close()
        stmt.close()
        readTime = System.currentTimeMillis() - readStart

        // Delete all records
        val deleteStart = System.currentTimeMillis()
        connection.createStatement().executeUpdate("DELETE FROM users")
        deleteTime = System.currentTimeMillis() - deleteStart

        connection.close()

    } catch (e: Exception) {
        println("Error: ${e.message}")
        e.printStackTrace()
    }

    val totalTime = System.currentTimeMillis() - totalStart

    // Write metrics
    val metrics = """
        Database Benchmark - Kotlin
        ==========================
        Total execution time: $totalTime ms
        Insert time (10,000 records): $insertTime ms
        Read time (count): $readTime ms
        Delete time: $deleteTime ms
        Records processed: $recordCount
    """.trimIndent()

    File("metrics.txt").writeText(metrics)
    println("Kotlin database operations completed in $totalTime ms")
}