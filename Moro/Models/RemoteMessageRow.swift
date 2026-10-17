import Foundation

struct RemoteMessageRow: Codable, Sendable {
    let id: UUID
    let recipe_id: UUID
    let sender_id: UUID
    let body: String
    var photo_path: String?
    var audio_path: String?
}
