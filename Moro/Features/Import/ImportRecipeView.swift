import SwiftUI
import SwiftData
import PhotosUI
import VisionKit

struct ImportRecipeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CloudStore.self) private var cloud
    @State private var photos: [PhotosPickerItem] = []
    @State private var scanning = false
    @State private var busy = false
    @State private var error: String?
    @State private var draft: Recipe?
    private let recognizer = TextRecognizer()
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 28) {
                Text("How does\nit live today?").font(MoroTheme.title(36))
                Text("A handwritten card, a photo, or a message.").foregroundStyle(MoroTheme.muted)
                if VNDocumentCameraViewController.isSupported {
                    Button("Scan a recipe", systemImage: "doc.viewfinder") { scanning = true }
                        .frame(minHeight: 54).accessibilityIdentifier("scan-recipe")
                }
                PhotosPicker(selection: $photos, maxSelectionCount: 10, matching: .images) {
                    Label("Choose recipe photos", systemImage: "photo.on.rectangle").frame(minHeight: 54)
                }.accessibilityIdentifier("import-photos")
                Button("Type or paste a recipe", systemImage: "text.alignleft", action: createBlank)
                    .frame(minHeight: 54).accessibilityIdentifier("type-recipe")
                if busy { ProgressView("Reading your recipe…") }
                Spacer()
                Text("English · 简体中文 · 繁體中文\nText recognition runs on this iPhone. Review every amount before saving.")
                    .font(.footnote).foregroundStyle(MoroTheme.muted).lineSpacing(6)
            }
            .padding(26).background(MoroTheme.paper)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Close", action: dismiss.callAsFunction) } }
            .disabled(busy)
            .task(id: photos) { await importPhotos() }
            .fullScreenCover(isPresented: $scanning) {
                DocumentScanner(onScan: scanComplete, onCancel: { scanning = false }, onError: scanFailed)
                    .ignoresSafeArea()
            }
            .sheet(item: $draft) { recipe in
                NavigationStack { ImportReviewView(recipe: recipe, onSaved: dismiss.callAsFunction) }
            }
            .alert("Couldn’t read the recipe", isPresented: errorPresented) { Button("OK") { error = nil } } message: { Text(error ?? "") }
        }
    }
    private var errorPresented: Binding<Bool> { Binding(get: { error != nil }, set: { if !$0 { error = nil } }) }
    private func createBlank() { createDraft(text: "", images: []) }
    private func createDraft(text: String, images: [Data]) {
        let recipe = Recipe(title: "Untitled recipe", originalText: text, sourceImages: images, isDraft: true)
        recipe.cloudAccountID = cloud.userID?.uuidString
        recipe.cloudOwnerID = cloud.userID?.uuidString
        context.insert(recipe)
        do { try context.save(); draft = recipe } catch { self.error = error.localizedDescription }
    }
    private func importPhotos() async {
        guard !photos.isEmpty else { return }
        busy = true
        defer { busy = false }
        do {
            var pages: [Data] = []
            for photo in photos {
                if let data = try await photo.loadTransferable(type: Data.self) { pages.append(data) }
            }
            let text = (try? await recognizer.recognize(images: pages)) ?? ""
            createDraft(text: text, images: pages)
        } catch { self.error = error.localizedDescription }
    }
    private func scanComplete(_ pages: [Data]) {
        scanning = false
        Task {
            busy = true
            defer { busy = false }
            createDraft(text: (try? await recognizer.recognize(images: pages)) ?? "", images: pages)
        }
    }
    private func scanFailed(_ message: String) { scanning = false; error = message }
}
