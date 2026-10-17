import Foundation

enum RecipeSection: String, CaseIterable, Identifiable {
    case recipe = "Recipe", ingredients = "Ingredients", tools = "Tools"
    var id: Self { self }
}
