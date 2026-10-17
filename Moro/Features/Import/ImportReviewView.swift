import SwiftUI
import SwiftData

struct ImportReviewView: View {
    @Bindable var recipe: Recipe
    var onSaved: () -> Void = {}
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var error: String?
    var valid: Bool { !recipe.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !recipe.method.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var body: some View {
        Form {
            Section("Your recipe") {
                TextField("Recipe name", text: $recipe.title).accessibilityIdentifier("recipe-title")
                TextField("Recipe from", text: $recipe.author)
            }
            if !recipe.sourceImages.isEmpty {
                Section("Original scan") {
                    ScrollView(.horizontal) {
                        HStack {
                            ForEach(Array(recipe.sourceImages.enumerated()), id: \.offset) { page in
                                if let image = UIImage(data: page.element) {
                                    Image(uiImage: image).resizable().scaledToFit().frame(height: 220).accessibilityLabel("Original scan page \(page.offset + 1)")
                                }
                            }
                        }
                    }
                }
            }
            Section("Source text") {
                TextEditor(text: $recipe.originalText).frame(minHeight: 140).accessibilityIdentifier("source-text")
                Text("Correct the transcription here. Cloud organization isn’t connected yet; arrange the ingredients and steps below.")
                    .font(.footnote).foregroundStyle(MoroTheme.muted)
            }
            Section("Ingredients · one per line") {
                TextField("For example: 3 eggs", text: $recipe.ingredients, axis: .vertical).lineLimit(4...12)
                    .accessibilityIdentifier("recipe-ingredients")
            }
            Section("Tools · one per line") {
                TextField("Pan, bowl…", text: $recipe.equipment, axis: .vertical).lineLimit(3...8)
            }
            Section("Steps · one action per line") {
                TextField("Write the method", text: $recipe.method, axis: .vertical).lineLimit(5...20)
                    .accessibilityIdentifier("recipe-method")
            }
            Section { Text("The original wording stays with your recipe. Nothing is translated automatically.").font(.footnote) }
        }
        .scrollContentBackground(.hidden).background(MoroTheme.paper)
        .navigationTitle("Review recipe").navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { Button("Keep draft", action: keepDraft) }
            ToolbarItem(placement: .topBarTrailing) { Button("Save", action: save).disabled(!valid).accessibilityIdentifier("save-recipe") }
        }
        .alert("Couldn’t save recipe", isPresented: errorPresented) { Button("OK") { error = nil } } message: { Text(error ?? "") }
    }
    private var errorPresented: Binding<Bool> { Binding(get: { error != nil }, set: { if !$0 { error = nil } }) }
    private func keepDraft() {
        do { try context.save(); dismiss() } catch { self.error = error.localizedDescription }
    }
    private func save() {
        let previousDraft = recipe.isDraft
        recipe.isDraft = false
        do { try context.save(); dismiss(); onSaved() }
        catch { recipe.isDraft = previousDraft; self.error = error.localizedDescription }
    }
}
