import SwiftUI
import SwiftData

struct ImportReviewView: View {
    @Bindable var recipe: Recipe
    var onSaved: () -> Void = {}
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CloudStore.self) private var cloud
    @State private var organizing = false
    @State private var organized = false
    @State private var cloudSaved = false
    @State private var syncing = false
    @State private var translation = ""
    @FocusState private var editingText: RecipeEditorField?
    @State private var error: String?
    var valid: Bool { !recipe.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !recipe.method.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var body: some View {
        Form {
            Section("Your recipe") {
                TextField("Recipe name", text: $recipe.title).focused($editingText, equals: .title).accessibilityIdentifier("recipe-title")
                TextField("Recipe from", text: $recipe.author).focused($editingText, equals: .author)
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
                TextEditor(text: $recipe.originalText).focused($editingText, equals: .source).frame(minHeight: 140).accessibilityIdentifier("source-text")
                Text("Keep the original wording here. Review all amounts after cloud processing.")
                    .font(.footnote).foregroundStyle(MoroTheme.muted)
            }
            Section("Organize with AI") {
                Picker("Optional translation", selection: $translation) {
                    Text("Keep original only").tag("")
                    Text("English").tag("English")
                    Text("简体中文").tag("简体中文")
                    Text("繁體中文").tag("繁體中文")
                }
                Button(organizing ? "Organizing…" : organized ? "Organize again" : "Organize recipe") { organize() }
                    .disabled(organizing || cloud.userID == nil || (recipe.originalText.isEmpty && recipe.sourceImages.isEmpty))
                Text("Sends this source to Moro’s Google Cloud processor. Sign in on the You tab first. AI can misread handwriting; confirm every quantity.").font(.footnote)
                if !recipe.warningText.isEmpty { Text(recipe.warningText).foregroundStyle(MoroTheme.red) }
                if !recipe.translatedText.isEmpty { Text(recipe.translatedText) }
            }
            if cloud.userID != nil && valid {
                Section("Family account") {
                    Button(syncing ? "Uploading…" : cloudSaved ? "Saved to cloud" : "Save to your cloud cookbook") {
                        syncing = true
                        Task {
                            defer { syncing = false }
                            do { try await cloud.publish(recipe); try context.save(); cloudSaved = true } catch { self.error = error.localizedDescription }
                        }
                    }.disabled(syncing)
                    Text("Uploads this recipe, its original scans, and recordings to your private account. Gift it to give someone access.").font(.footnote)
                }
            }
            Section("A voice from your kitchen") {
                AudioNoteControl(title: "Recipe introduction", data: $recipe.noteAudio)
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    AudioNoteControl(title: "Step \(index + 1): \(step.title)", data: Binding(get: { recipe.stepAudio[String(index)] }, set: { recipe.stepAudio[String(index)] = $0 }), limit: 60)
                }
            }
            Section("Ingredients · one per line") {
                TextField("For example: 3 eggs", text: $recipe.ingredients, axis: .vertical).focused($editingText, equals: .ingredients).lineLimit(4...12)
                    .accessibilityIdentifier("recipe-ingredients")
            }
            Section("Tools · one per line") {
                TextField("Pan, bowl…", text: $recipe.equipment, axis: .vertical).focused($editingText, equals: .equipment).lineLimit(3...8)
            }
            Section("Steps · one action per line") {
                Text("Changing steps clears their recordings so guidance stays matched to the right action.").font(.footnote)
                TextField("Write the method", text: $recipe.method, axis: .vertical).focused($editingText, equals: .method).lineLimit(5...20)
                    .accessibilityIdentifier("recipe-method")
            }
            Section { Text("The original wording stays with your recipe. Nothing is translated automatically.").font(.footnote) }
        }
        .scrollContentBackground(.hidden).background(MoroTheme.paper)
        .navigationTitle("Review recipe").navigationBarTitleDisplayMode(.inline)
        .onChange(of: [recipe.title, recipe.author, recipe.originalText, recipe.ingredients, recipe.equipment, recipe.method]) { cloudSaved = false }
        .onChange(of: recipe.noteAudio) { cloudSaved = false }
        .onChange(of: recipe.stepAudio) { cloudSaved = false }
        .onChange(of: recipe.method) {
            recipe.stepAudio.removeAll()
            recipe.cloudAudioPaths = recipe.cloudAudioPaths.filter { $0.key == "intro" }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { editingText = nil } }
            ToolbarItem(placement: .topBarLeading) { Button("Keep draft", action: keepDraft) }
            ToolbarItem(placement: .topBarTrailing) { Button("Save", action: save).disabled(!valid).accessibilityIdentifier("save-recipe") }
        }
        .alert("Couldn’t save recipe", isPresented: errorPresented) { Button("OK") { error = nil } } message: { Text(error ?? "") }
    }
    private var errorPresented: Binding<Bool> { Binding(get: { error != nil }, set: { if !$0 { error = nil } }) }
    private func organize() {
        editingText = nil
        organizing = true
        Task {
            defer { organizing = false }
            do {
                let result = try await ImportOrganizer.organize(recipe, cloud: cloud, translation: translation)
                recipe.title = result.title
                if !result.author.isEmpty { recipe.author = result.author }
                recipe.ingredients = result.ingredients.joined(separator: "\n")
                recipe.equipment = result.equipment.joined(separator: "\n")
                recipe.method = result.steps.joined(separator: "\n")
                recipe.sourceLanguage = result.sourceLanguage
                recipe.warningText = result.warnings.joined(separator: "\n")
                recipe.translatedText = result.translation
                organized = true
                try context.save()
            } catch { self.error = error.localizedDescription }
        }
    }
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
