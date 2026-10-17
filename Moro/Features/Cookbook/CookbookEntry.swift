import Foundation

/// Lazy stacks flatten ForEach children; a draft and saved card need distinct identities.
struct CookbookEntry: Identifiable {
    let recipe: Recipe
    let draft: Bool
    var id: String { "\(draft ? "draft" : "saved")-\(recipe.id)" }
}
