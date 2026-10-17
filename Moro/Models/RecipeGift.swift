import Foundation

struct RecipeGift: Codable, Identifiable, Sendable {
    let id: UUID
    let recipe_id: UUID
    let sender_id: UUID
    var recipient_id: UUID?
    var recipient_email: String?
    let message: String
    var greeting_path: String?
    var revoked_at: String?
    var expires_at: String?
}
