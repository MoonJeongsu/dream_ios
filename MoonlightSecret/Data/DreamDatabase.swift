import Foundation
import SQLite3

final class DreamDatabase {
    static let shared = DreamDatabase()

    private var db: OpaquePointer?
    private let queue = DispatchQueue(label: "com.moons.dream.database")
    private let sqliteTransient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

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
        url.path.withCString { sqlite3_open($0, &db) }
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

    func replaceAll(_ entries: [DreamEntry]) {
        queue.sync {
            let sql = "INSERT INTO dreams (keyword, interpretation, fullText) VALUES (?, ?, ?);"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }

            sqlite3_exec(db, "BEGIN TRANSACTION;", nil, nil, nil)
            sqlite3_exec(db, "DELETE FROM dreams;", nil, nil, nil)
            for entry in entries {
                sqlite3_reset(stmt)
                sqlite3_clear_bindings(stmt)
                bindText(stmt, index: 1, entry.keyword)
                bindText(stmt, index: 2, entry.interpretation)
                bindText(stmt, index: 3, entry.fullText)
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
            guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return [] }
            defer { sqlite3_finalize(stmt) }
            bindText(stmt, index: 1, "%\(query)%")
            while sqlite3_step(stmt) == SQLITE_ROW {
                results.append(
                    DreamEntry(
                        id: sqlite3_column_int64(stmt, 0),
                        keyword: columnText(stmt, index: 1),
                        interpretation: columnText(stmt, index: 2),
                        fullText: columnText(stmt, index: 3)
                    )
                )
            }
            return results
        }
    }

    private func bindText(_ stmt: OpaquePointer?, index: Int32, _ value: String) {
        value.withCString { pointer in
            sqlite3_bind_text(stmt, index, pointer, -1, sqliteTransient)
        }
    }

    private func columnText(_ stmt: OpaquePointer?, index: Int32) -> String {
        guard let pointer = sqlite3_column_text(stmt, index) else { return "" }
        return String(cString: pointer)
    }
}
