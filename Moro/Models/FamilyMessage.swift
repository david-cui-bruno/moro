import Foundation
import SwiftData

@Model
final class FamilyMessage {
    var id: UUID
    var recipeID: UUID
    var text: String
    var photo: Data?
    var createdAt: Date
    init(recipeID: UUID, text: String, photo: Data? = nil) {
        id = UUID()
        self.recipeID = recipeID
        self.text = text
        self.photo = photo
        createdAt = .now
    }
}
