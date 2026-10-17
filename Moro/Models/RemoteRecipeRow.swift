import Foundation

struct RemoteRecipeRow: Codable, Sendable {
    let id: UUID
    let owner_id: UUID
    let payload: RecipePayload
}
