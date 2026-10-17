import Foundation
import SwiftData

@Model
final class Recipe {
    var id: UUID
    var title: String
    var author: String
    var ingredients: String
    var equipment: String
    var method: String
    var originalText: String
    var sourceImages: [Data]
    var createdAt: Date
    var isSample: Bool
    var isDraft: Bool
    var saved: Bool
    var remoteID: String? = nil
    var cloudOwnerID: String? = nil
    var cloudAccountID: String? = nil
    var sourceLanguage: String = ""
    var warningText: String = ""
    var translatedText: String = ""
    var cloudSourcePaths: [String] = []
    @Attribute(.externalStorage) var noteAudio: Data? = nil
    var stepAudio: [String: Data] = [:]
    var cloudAudioPaths: [String: String] = [:]

    init(title: String, author: String = "You", ingredients: String = "", equipment: String = "", method: String = "", originalText: String = "", sourceImages: [Data] = [], isSample: Bool = false, isDraft: Bool = false) {
        self.id = UUID()
        self.title = title
        self.author = author
        self.ingredients = ingredients
        self.equipment = equipment
        self.method = method
        self.originalText = originalText
        self.sourceImages = sourceImages
        self.createdAt = .now
        self.isSample = isSample
        self.isDraft = isDraft
        self.saved = true
    }

    var steps: [CookingStep] {
        if isSample && method == CookingStep.tomatoEggs.map(\.instruction).joined(separator: "\n") { return CookingStep.tomatoEggs }
        return method.split(whereSeparator: \.isNewline).enumerated().map {
            CookingStep(id: $0.offset, title: "Step \($0.offset + 1)", instruction: String($0.element), symbol: "fork.knife", duration: 0)
        }
    }

    static func sample() -> Recipe {
        Recipe(title: "Tomato eggs & rice", author: "Mom", ingredients: "Rice · 1 cup dry\nEggs · 3\nTomatoes · 2 medium\nScallion · 1\nNeutral oil · 2 tbsp\nKetchup · 1 tbsp\nSalt · to taste", equipment: "Rice cooker, pot & measuring cup\nRice paddle\nPan & spatula\nBowl & chopsticks\nKnife & cutting board\nPlate for cooked eggs", method: CookingStep.tomatoEggs.map(\.instruction).joined(separator: "\n"), isSample: true)
    }
}
