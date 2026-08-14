import Foundation

struct DreamEntry: Identifiable, Codable {
    let id: Int64
    let keyword: String
    let interpretation: String
    let fullText: String
}

struct LineItem: Identifiable, Codable {
    let id: Int
    let title: String
    let body: String
    let imageRes: String?
}

struct DreamJSON: Codable {
    let keyword: String
    let interpretation: String
    let fullText: String
}

struct LineJSON: Codable {
    let id: Int
    let title: String
    let body: String
    let imageRes: String?
}

struct TojeongTablesJSON: Codable {
    let month: [String: Int]
    let day: [String: [String: Int]]
}
