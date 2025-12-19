const sqlite3 = require('sqlite3').verbose();
const fs = require('fs');
const path = require('path');
const { performance } = require('perf_hooks');

async function main() {
    const startTime = performance.now();
    const dbPath = path.join(__dirname, 'test.db');
    
    // Connect to SQLite database
    const db = new sqlite3.Database(dbPath);

    // Create table
    await new Promise((resolve, reject) => {
        db.run(`
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                email TEXT NOT NULL
            )
        `, (err) => err ? reject(err) : resolve());
    });

    // Clear existing data
    await new Promise((resolve, reject) => {
        db.run("DELETE FROM users", (err) => err ? reject(err) : resolve());
    });

    // Insert 10,000 records
    const insertStart = performance.now();
    
    await new Promise((resolve, reject) => {
        db.run("BEGIN TRANSACTION", (err) => err ? reject(err) : resolve());
    });

    const stmt = db.prepare("INSERT INTO users (name, email) VALUES (?, ?)");
    
    for (let i = 1; i <= 10000; i++) {
        await new Promise((resolve, reject) => {
            stmt.run([`User ${i}`, `user${i}@example.com`], (err) => {
                err ? reject(err) : resolve();
            });
        });
    }

    await new Promise((resolve, reject) => {
        stmt.finalize((err) => err ? reject(err) : resolve());
    });

    await new Promise((resolve, reject) => {
        db.run("COMMIT", (err) => err ? reject(err) : resolve());
    });

    const insertTime = performance.now() - insertStart;

    // Read all records
    const readStart = performance.now();
    const count = await new Promise((resolve, reject) => {
        db.get("SELECT COUNT(*) as count FROM users", (err, row) => {
            err ? reject(err) : resolve(row.count);
        });
    });
    const readTime = performance.now() - readStart;

    // Delete all records
    const deleteStart = performance.now();
    await new Promise((resolve, reject) => {
        db.run("DELETE FROM users", (err) => err ? reject(err) : resolve());
    });
    const deleteTime = performance.now() - deleteStart;

    const totalTime = performance.now() - startTime;

    // Close database
    db.close();

    // Write metrics
    const metrics = `
Database Benchmark - JavaScript (Node.js)
=========================================
Total execution time: ${totalTime.toFixed(2)} ms
Insert time (10,000 records): ${insertTime.toFixed(2)} ms
Read time (count): ${readTime.toFixed(2)} ms
Delete time: ${deleteTime.toFixed(2)} ms
Records processed: ${count}
    `;

    fs.writeFileSync(path.join(__dirname, 'metrics.txt'), metrics);
    console.log(`JavaScript database operations completed in ${totalTime.toFixed(2)} ms`);
}

main().catch(console.error);