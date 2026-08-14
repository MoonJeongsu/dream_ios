import Foundation

struct TojeongCalculator {
    static let leapMonth = 31
    private static let yearCycle = [5, 6, 7, 8, 1, 2, 3, 4]

    let monthTable: [Int: Int]
    let dayTable: [Int: [Int: Int]]

    func calculate(birthYear: Int, month: Int, day: Int, queryYear: Int = Calendar.current.component(.year, from: Date())) -> String? {
        guard birthYear > 0, birthYear <= queryYear else { return nil }
        guard (1...12).contains(month) || month == Self.leapMonth else { return nil }
        guard (1...31).contains(day) else { return nil }

        let offset = queryYear - birthYear + 1
        guard offset >= 1 else { return nil }

        guard let middle = monthTable[month],
              let lower = dayTable[month]?[day] else { return nil }

        let upper = mapYear(offset: offset)
        return "\(upper)\(middle)\(lower)"
    }

    private func mapYear(offset: Int) -> Int {
        let normalized = ((offset - 1) % 8 + 8) % 8
        return Self.yearCycle[normalized]
    }
}
