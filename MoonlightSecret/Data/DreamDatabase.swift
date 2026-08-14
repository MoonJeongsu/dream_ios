import Foundation
import SQLite3

final class DreamDatabase {
    static let shared = DreamDatabase()

    private var db: OpaquePointer?
    private let queue = DispatchQueue(label: "com.moons.dream.database")

    private init() {
        openDatabase()
        createTable()
    }

    deinit {
        if db != nil { sqlite3_close(db) }
    }

    private func openDatabase() {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("moons_dream.sqlite")
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        sqlite3_open(url.path, &db)
    }

    private func createTable() {
        let sql = """
        CREATE TABLE IF NOT EXISTS dreams (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            keyword TEXT NOT NULL,
            interpretation TEXT NOT NULL,
            fullText TEXT NOT NULL
        );
        CREATE INDEX IF NOT EXISTS idx_dreams_keyword ON dreams(keyword);
        """
        queue.sync {
            sql.withCString { sqlite3_exec(db, $0, nil, nil, nil) }
        }
    }

    func count() -> Int {
        queue.sync {
            var count = 0
            let sql = "SELECT COUNT(*) FROM dreams;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return 0 }
            defer { sqlite3_finalize(stmt) }
            if sqlite3_step(stmt) == SQLITE_ROW {
                count = Int(sqlite3_column_int(stmt, 0))
            }
            return count
        }
    }

    func insertAll(_ entries: [DreamEntry]) {
        queue.sync {
            let sql = "INSERT INTO dreams (keyword, interpretation, fullText) VALUES (?, ?, ?);"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }

            sqlite3_exec(db, "BEGIN TRANSACTION;", nil, nil, nil)
            for entry in entries {
                sqlite3_reset(stmt)
                sqlite3_bind_text(stmt, 1, entry.keyword, -1, nil)
                sqlite3_bind_text(stmt, 2, entry.interpretation, -1, nil)
                sqlite3_bind_text(stmt, 3, entry.fullText, -1, nil)
                sqlite3_step(stmt)
            }
            sqlite3_exec(db, "COMMIT;", nil, nil, nil)
        }
    }

    func search(_ query: String) -> [DreamEntry] {
        queue.sync {
            var results: [DreamEntry] = []
            let sql = """
            SELECT id, keyword, interpretation, fullText FROM dreams
            WHERE keyword LIKE ? ORDER BY keyword LIMIT 300;
            """
            var stmt: OpaquePointer?
            let pattern = "%\(query)%"
            guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return [] }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, pattern, -1, nil)
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = sqlite3_column_int64(stmt, 0)
                let keyword = String(cString: sqlite3_column_text(stmt, 1))
                let interpretation = String(cString: sqlite3_column_text(stmt, 2))
                let fullText = String(cString: sqlite3_column_text(stmt, 3))
                results.append(DreamEntry(id: id, keyword: keyword, interpretation: interpretation, fullText: fullText))
            }
            return results
        }
    }
}
