import Foundation

struct RecipePayload: Codable, Sendable {
    var title: String
    var author: String
    var ingredients: String
    var equipment: String
    var method: String
    var originalText: String
    var isSample: Bool
    var sourceLanguage: String
    var warningText: String
    var translatedText: String
    var sourcePaths: [String]
    var audioPaths: [String: String]
    @MainActor init(recipe: Recipe) {
        title=recipe.title; author=recipe.author; ingredients=recipe.ingredients; equipment=recipe.equipment
        method=recipe.method; originalText=recipe.originalText; isSample=recipe.isSample
        sourceLanguage=recipe.sourceLanguage; warningText=recipe.warningText; translatedText=recipe.translatedText
        sourcePaths=recipe.cloudSourcePaths; audioPaths=recipe.cloudAudioPaths
    }
}
