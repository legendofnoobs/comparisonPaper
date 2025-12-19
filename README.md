# Programming Language Performance Benchmarks

This project contains a comprehensive comparison of various programming languages across different performance benchmarks. The goal is to evaluate the execution time, memory usage, and efficiency of each language in handling common programming tasks.

## 📂 Project Structure

The project is organized by programming language, with each language directory containing subdirectories for specific benchmark categories.

### Supported Languages
- **Dart** (`dart/`)
- **Go** (`golang/`)
- **JavaScript** (`js/`)
- **Kotlin** (`kotlin/`)
- **Ruby** (`ruby/`)
- **Rust** (`rust/`)

### Benchmark Categories
Each language implementation covers the following domains:

1.  **Sorting** (`sorting/`)
    -   **Goal**: Sort a large array of integers (e.g., 1,000,000 elements).
    -   **Metrics**: Execution time, Memory usage.
2.  **Word Count** (`word_count/`)
    -   **Goal**: specific frequency analysis on a large text file.
    -   **Metrics**: Execution time, processing speed.
3.  **File I/O** (`file_io/` or `file_input_output/`)
    -   **Goal**: Measure read/write performance on disk operations.
4.  **Database** (`database/`)
    -   **Goal**: Simulate database interactions or logical data processing.

## 📦 Dependencies & Setup

Some language implementations (specifically for Database and File I/O benchmarks) require external packages. Ensure you run the following commands in the respective directories before executing the benchmarks:

### JavaScript (Node.js)
Required for **Database** (`sqlite3`).
```bash
cd js/database
npm install
```

### Dart
Required for **Database**, **File I/O**, **Sorting**, **Word Count** (Shared `pubspec.yaml`).
```bash
cd dart/[benchmark_dir]
dart pub get
```

### Ruby
Required for **Database** (`sqlite3` gem).
```bash
cd ruby/database
bundle install
```

### Go (Golang)
Required for **Database** (`modernc.org/sqlite`).
```bash
cd golang/database
go mod tidy
```

### Rust
Calculated automatically by Cargo, but first run might take longer to compile dependencies (`rusqlite`).
```bash
cd rust/database
cargo build --release
```

## 🚀 Usage

Navigate to the specific language and benchmark directory to run the tests.
> Note: Some benchmarks require additional setup or dependencies (as listed above).

### Prerequisites
Ensure you have the necessary runtime or compiler installed for the language you wish to test:
-   **Node.js** for JavaScript
-   **Rust** (Cargo)
-   **Go**
-   **Dart SDK**
-   **Kotlin** compiler/runtime
-   **Ruby** interpreter

**Dart:**
```bash
cd dart/sorting
dart main.dart
```

**Go:**
```bash
cd golang/sorting
go run main.go
```

**JavaScript:**
```bash
cd js/sorting
node index.js
```

**Kotlin:**
```bash
cd kotlin/sorting
kotlinc main.kt -include-runtime -d main.jar && java -jar main.jar
```

**Ruby:**
```bash
cd ruby/sorting
ruby main.rb
```

**Rust:**
```bash
cd rust/sorting
cargo run --release
```

## Note:

Some benchmarks generate local result files (e.g., `results.txt`, `metrics.txt`) containing detailed statistics about the run. Check these files after execution for precise data.

## 🧪 Benchmark Methodology & Steps

This section details the specific implementation logical steps for each benchmark test, ensuring a fair comparison across languages.

### 1. Sorting Benchmark
**Goal:** CPU and Memory performance testing.
*   **Implementation Steps:**
    1.  **Generation**: Create an array of **1,000,000** random integers.
    2.  **Memory Check**: Record heap memory usage.
    3.  **Execution**: Sort the array using the language's standard library sort function (e.g., `Arrays.sort`, `Vec::sort`).
    4.  **Verification**: Iterate through the array to ensure `arr[i] <= arr[i+1]`.
    5.  **Metrics**: Record execution time (ms) and peak memory delta.

### 2. Word Count Benchmark
**Goal:** String manipulation, RegEx performance, and Map/Dictionary efficiency.
*   **Implementation Steps:**
    1.  **Preparation**: Ensure a large `input.txt` exists (typically repeated "Lorem Ipsum" text ≈ 300KB - 600KB).
    2.  **IO Read**: Load the entire file content into memory.
    3.  **Tokenization**: Split text into words using Regular Expressions (e.g., `\b\w+\b`) and normalize to lowercase.
    4.  **Counting**: Iterate tokens and populate a Hash Map/Dictionary `{ word: count }`.
    5.  **Reporting**: Sort and list the top 10 most frequent words.

### 3. File I/O Benchmark
**Goal:** Disk read/write throughput and line-by-line processing.
*   **Implementation Steps:**
    1.  **Generation**: Create `input.txt` containing **100,000** lines of numbers (1 to 100,000).
    2.  **Processing**: Open the file and stream/read it line-by-line.
    3.  **Computation**: Parse each line as a number and calculate the running total sum.
    4.  **Output**: Write the final sum to `output.txt`.
    5.  **Metrics**: Measure total time to read, parse, sum, and write.

### 4. Database Benchmark
**Goal:** Database driver overhead and transactional write performance.
*   **Implementation Steps:**
    1.  **Setup**: Connect to a local SQLite database (`test.db`).
    2.  **Optimization**: Enable performance flags (e.g., `PRAGMA synchronous = OFF`, `journal_mode = MEMORY`).
    3.  **Insert**: Execute a transaction to insert **10,000** records (`INSERT INTO users...`).
    4.  **Read**: Perform a `SELECT COUNT(*)` query.
    5.  **Delete**: Execute a `DELETE FROM users` to clear the table.
    6.  **Metrics**: Record time for each operation (Insert, Read, Delete) individually.

## 📊 Qualitative Language Analysis (Results):

The following section provides a comparative analysis of the programming languages included in this project, focusing on their architectural and functional characteristics.

### Language Use Case Summary

| Language | Main Uses | Other Uses |
| :--- | :--- | :--- |
| **Dart** | Client-side development | Flutter, cross-platform UI |
| **Go** | High-performance microservices | Simplicity and scalability |
| **JavaScript** | Web development | Massive ecosystem, relaxed type safety |
| **Kotlin** | Android development | Modern, concise alternative to Java |
| **Ruby** | Web development (Rails) | Developer happiness and productivity |
| **Rust** | Systems-level performance | Memory safety without garbage collection |

## 📊 Quantitative Performance Analysis

The following tables summarize the benchmark results collected from the local environment. All time measurements are normalized to milliseconds (ms).

### 1. Execution Time Summary (Lower is Better)

| Language | Sorting (1M Ints) | Word Count (Text) | File I/O (100k Lines) | Database (10k Ops) |
| :--- | :--- | :--- | :--- | :--- |
| **Dart** | 663.00 ms | 56.00 ms | 43.00 ms | 2024.00 ms |
| **Go** | 85.58 ms | 50.65 ms | 296.37 ms | 1373.99 ms |
| **JavaScript** | 286.36 ms | **22.66 ms** | **30.20 ms** | 1071.56 ms |
| **Kotlin** | 272.00 ms | 185.00 ms | 107.00 ms | 275.00 ms |
| **Ruby** | 441.99 ms | 85.72 ms | 105.72 ms | **93.67 ms** |
| **Rust** | **34.58 ms** | 24.33 ms | 454.25 ms | 1135.77 ms |

> **Note**: Execution times for interpreted languages (JS, Ruby) can vary significantly based on JIT warmup. Rust and Go times are generally consistent. Database and File I/O benchmarks may be heavily influenced by disk caching and specific driver implementations (e.g., in-memory vs. disk SQLite).

### 2. File I/O Performance (100k Lines)

| Language | Execution Time (ms) | Speed (ms/line) |
| :--- | :--- | :--- |
| **JavaScript** | **30.20** | **0.0003** |
| **Dart** | 43.00 | 0.0004 |
| **Ruby** | 105.72 | 0.0011 |
| **Kotlin** | 107.00 | 0.0011 |
| **Go** | 296.37 | 0.0030 |
| **Rust** | 454.25 | 0.0045 |

> **Note**: File I/O benchmarks are highly sensitive to buffering strategies and filesystem caching. JavaScript's Node.js and Dart likely benefited from aggressive buffering or asynchronous optimizations during this run.

### 3. Memory Usage (Sorting Benchmark)

| Language | Memory Increase (MB) |
| :--- | :--- |
| **Rust** | ~4.0 MB |
| **Go** | ~7.8 MB |
| **Dart** | ~11.1 MB |
| **JavaScript** | ~21.4 MB |
| **Kotlin** | ~42.7 MB |
| **Ruby** | ~0.01 MB* |

> \* *Ruby's reported memory delta is exceptionally low, potentially indicating optimization differences or measurement limitations in the benchmark script.*

### 4. Word Count Performance & Accuracy

| Language | Execution Time (ms) | Unique Words Found | Most Frequent Word |
| :--- | :--- | :--- | :--- |
| **JavaScript** | **22.66** | 78 | 'the' (5000) |
| **Rust** | 24.33 | 77 | 'the' (3000) |
| **Go** | 50.65 | 81 | 'the' (3000) |
| **Dart** | 56.00 | 84 | "is" (2500) |
| **Ruby** | 85.72 | 83 | "in" (4000) |
| **Kotlin** | 185.00 | 83 | 'the' (5000) |

> **Note**: Slight variations in "Unique Words Found" suggest differences in how each language's regex engine or string splitting logic handles edge cases (e.g., punctuation, case sensitivity).

### 5. Database Operation Breakdown (10k Records)

| Language | Insert (ms) | Read (ms) | Delete (ms) | Total (ms) |
| :--- | :--- | :--- | :--- | :--- |
| **Ruby** | 89.62 | 1.22 | **0.24** | **93.67** |
| **Kotlin** | **30.00** | 2.00 | 1.00 | 275.00 |
| **Rust** | 224.94 | **0.16** | 190.67 | 1135.77 |
| **JavaScript** | 700.90 | 0.57 | 73.28 | 1071.56 |
| **Go** | 428.58 | ~0.00 | 410.50 | 1373.99 |
| **Dart** | 424.33 | 1.33 | 408.00 | 2024.00 |



### Feature Comparison Matrix

| Feature | Dart | Go (Golang) | JavaScript | Kotlin | Ruby | Rust |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Primary Paradigms** | Object-Oriented (Class-based), Functional, Imperative | Imperative, Concurrent, Struct-oriented | Event-driven, Functional, Prototype-based OO | Object-Oriented, Functional, Imperative | Object-Oriented (Pure), Functional, Imperative | Multi-paradigm, Concurrent, Functional, Imperative |
| **Typing System** | Static (Sound null safety), Strong | Static, Strong, Inferred | Dynamic, Weak (Coercion) | Static, Strong, Inferred | Dynamic, Strong (Duck typing) | Static, Strong, Inferred, Affine types (Ownership) |
| **Bounds Checking** | Checked (Runtime) | Checked (Runtime) | Checked (Runtime) | Checked (Runtime) | Checked (Runtime) | Checked (Runtime, can be skipped with unsafe) |
| **Exception Handling** | `try-catch`, Unchecked Exceptions | Multi-value return (`error` interface), `panic/recover` | `try-catch`, `throw` Error objects | `try-catch`, Unchecked Exceptions | `begin-rescue-ensure`, `raise` | `Result<T, E>` (Monadic), `panic!` for unrecoverable |
| **Conditional Compilation** | Limited (`kIsWeb`, imports), Environment constants | Build tags (`// +build`), File suffixes (`_linux.go`) | Pre-processors (Babel), Bundlers (Webpack), Env vars | Gradle/Maven config, Platform-specific source sets | Runtime feature flags | Attributes (`#[cfg(target_os = "linux")]`), Feature flags |
| **Session Management (Web)** | Framework dependent (e.g., Shelf) | Standard Library (`net/http`) | Framework dependent (Express, Koa) | Framework dependent (Ktor, Spring) | Framework dependent (Rack, Rails) | Framework dependent (Actix, Axum) |
| **GUI Tooling** | **Flutter** (First-party, Native compiled) | Fyne, Gio (Third-party) | HTML/DOM (Electron), React Native | **Compose Multiplatform**, Swing/JavaFX | Tk (Standard), Shoes, GTK bindings | Tauri, Iced, Slint (Third-party) |

## 🎓 Conclusion: What to Choose?

Based on the quantitative metrics and qualitative features, here is a guide for selecting the right tool for your specific task:

### Choose **Rust** if:
*   You need **maximum performance** and low memory footprint (e.g., game engines, embedded systems).
*   Correctness and memory safety are critical (systems programming).
*   You are willing to accept a steeper learning curve for correctness guarantees.

### Choose **Go (Golang)** if:
*   You are building **cloud-native microservices** or networked systems.
*   You value execution speed but prefer a simpler syntax than Rust.
*   You need fast compile times and robust concurrency features (goroutines).

### Choose **JavaScript (Node.js)** if:
*   You are doing **Web Development** (Frontend + Backend full-stack).
*   You need the largest ecosystem of packages (NPM).
*   Fast startup time for I/O-heavy workloads (event-driven architecture).

### Choose **Kotlin** if:
*   You are developing for **Android** (Official language).
*   You are in the Java ecosystem (server-side Spring Boot) but want modern syntax.
*   You need strong type safety with excellent tooling support (IntelliJ).

### Choose **Ruby** if:
*   You prioritize **developer happiness** and rapid prototyping.
*   You are building web applications with **Ruby on Rails** (convention over configuration).
*   Scripting and data processing where coding speed > execution speed.

### Choose **Dart** if:
*   You are building Cross-Platform Mobile/Web/Desktop apps with **Flutter**.
*   You want a language that feels familiar (like Java/JS) but is optimized for client-side UI logic.
