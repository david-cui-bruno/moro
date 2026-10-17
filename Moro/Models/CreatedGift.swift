import Foundation

struct CreatedGift: Codable, Sendable {
    let id: UUID
    let token: String
    var url: URL? { URL(string: "moro://gift?token=\(token)") }
}
