import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if recipe.isSample {
                Image("PaperDish").resizable().scaledToFit().frame(height: 230).frame(maxWidth: .infinity).padding(12)
                    .background(MoroTheme.ink.opacity(0.03)).accessibilityHidden(true)
            } else {
                Image(systemName: "doc.text.image").font(.system(size: 60)).frame(height: 170).frame(maxWidth: .infinity).foregroundStyle(MoroTheme.muted)
            }
            VStack(alignment: .leading, spacing: 12) {
                Text("From \(recipe.author)").font(.subheadline).foregroundStyle(MoroTheme.muted)
                Text(recipe.title).font(MoroTheme.title(28))
                if recipe.isSample { Text("25 min · 2 servings").font(.subheadline).foregroundStyle(MoroTheme.muted) }
            }.padding(24).frame(maxWidth: .infinity, alignment: .leading).background(.white.opacity(0.25))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(recipe.isSample ? "From \(recipe.author), \(recipe.title), 25 min · 2 servings" : "From \(recipe.author), \(recipe.title)")
    }
}
