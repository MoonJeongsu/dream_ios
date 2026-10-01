import Foundation

final class DreamRepository: ObservableObject {
    private let database = DreamDatabase.shared
    private let seededKey = "dreams_seeded"
    private let seedLock = NSLock()

    func seedIfNeeded() {
        seedLock.lock()
        defer { seedLock.unlock() }

        if UserDefaults.standard.bool(forKey: seededKey) && database.count() > 0 { return }
        guard let url = Bundle.main.url(forResource: "dreams", withExtension: "json", subdirectory: "Data")
            ?? Bundle.main.url(forResource: "dreams", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONDecoder().decode([DreamJSON].self, from: data) else { return }

        let entries = json.enumerated().map { index, item in
            DreamEntry(id: Int64(index), keyword: item.keyword, interpretation: item.interpretation, fullText: item.fullText)
        }
        database.replaceAll(entries)
        UserDefaults.standard.set(true, forKey: seededKey)
    }

    func search(_ query: String) -> [DreamEntry] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return database.search(trimmed)
    }
}

final class LineRepository {
    private var cache: [LineItem]?

    func getLines() -> [LineItem] {
        if let cache { return cache }
        guard let url = Bundle.main.url(forResource: "lines", withExtension: "json", subdirectory: "Data"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONDecoder().decode([LineJSON].self, from: data) else { return [] }
        let items = json.map { item in
            LineItem(
                id: item.id,
                title: item.title,
                body: item.body.replacingOccurrences(of: "\\n", with: "\n"),
                imageRes: item.imageRes
            )
        }
        cache = items
        return items
    }

    func getLine(id: Int) -> LineItem? {
        getLines().first { $0.id == id }
    }

    func imageURL(for imageRes: String) -> URL? {
        Bundle.main.url(forResource: imageRes, withExtension: "jpg", subdirectory: "LineImages")
    }
}

final class TojeongRepository {
    private let calculator: TojeongCalculator
    private let fortunes: [String: String]

    init() {
        let tablesURL = Bundle.main.url(forResource: "tojeong_tables", withExtension: "json", subdirectory: "Data")
        let fortunesURL = Bundle.main.url(forResource: "tojeong_fortunes", withExtension: "json", subdirectory: "Data")

        var monthMap: [Int: Int] = [:]
        var dayMap: [Int: [Int: Int]] = [:]

        if let tablesURL, let data = try? Data(contentsOf: tablesURL),
           let tables = try? JSONDecoder().decode(TojeongTablesJSON.self, from: data) {
            monthMap = tables.month.reduce(into: [:]) { $0[Int($1.key)!] = $1.value }
            dayMap = tables.day.reduce(into: [:]) { result, pair in
                let month = Int(pair.key)!
                result[month] = pair.value.reduce(into: [:]) { $0[Int($1.key)!] = $1.value }
            }
        }

        calculator = TojeongCalculator(monthTable: monthMap, dayTable: dayMap)

        if let fortunesURL, let data = try? Data(contentsOf: fortunesURL),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data) {
            fortunes = decoded
        } else {
            fortunes = [:]
        }
    }

    func calculate(birthYear: Int, month: Int, day: Int) -> String? {
        calculator.calculate(birthYear: birthYear, month: month, day: day)
    }

    func getFortune(code: String) -> String? {
        fortunes[code]
    }
}
