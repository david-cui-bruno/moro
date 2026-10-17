import SwiftUI

struct RecipeOverviewContent: View {
    let recipe: Recipe
    @Binding var section: RecipeSection
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            if section == .recipe && recipe.isSample {
                Image("PaperDish").resizable().scaledToFit().frame(maxHeight: 185).frame(maxWidth: .infinity).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 10) {
                Text(recipe.title).font(MoroTheme.title())
                Text(recipe.isSample ? "From \(recipe.author) · 25 min · 2 servings" : "From \(recipe.author)")
                    .font(.subheadline).foregroundStyle(MoroTheme.muted)
            }
            Picker("Recipe section", selection: $section) {
                ForEach(RecipeSection.allCases) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            switch section {
            case .recipe:
                Text(recipe.isSample ? "Soft eggs, saucy tomatoes.\nSpoon over warm rice." : "Your family recipe, kept in your kitchen.")
                    .font(.body).lineSpacing(5)
                if let audio = recipe.noteAudio {
                    AudioNotePlayer(data: audio, title: "A message from \(recipe.author)")
                } else if recipe.isSample {
                    Label("Mom’s recording hasn’t been added yet", systemImage: "waveform.circle")
                        .font(.subheadline).foregroundStyle(MoroTheme.muted).padding(.vertical, 15)
                }
            case .ingredients:
                RecipeLinesView(text: recipe.ingredients, symbol: "leaf")
            case .tools:
                RecipeLinesView(text: recipe.equipment, symbol: "frying.pan")
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
