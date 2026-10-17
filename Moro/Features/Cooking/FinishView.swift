import SwiftUI
import SwiftData
import PhotosUI

struct FinishView: View {
    let recipe: Recipe
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CloudStore.self) private var cloud
    @State private var sending = false
    @State private var selection: PhotosPickerItem?
    @State private var photo: Data?
    @State private var note = ""
    @FocusState private var noteFocused: Bool
    @State private var error: String?
    var body: some View {
        let photoLabel = FinishPhotoView(photo: photo)
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                Text("Your turn\nat the table.").font(MoroTheme.title(36))
                PhotosPicker(selection: $selection, matching: .images) {
                    photoLabel
                }
                TextField("Say thanks to \(recipe.author)…", text: $note, axis: .vertical)
                    .focused($noteFocused)
                    .lineLimit(2...4).padding(16).background(.white.opacity(0.4), in: .rect(cornerRadius: 12))
                if let photo, let image = UIImage(data: photo) {
                    ShareLink(item: Image(uiImage: image), preview: SharePreview(recipe.title, image: Image(uiImage: image))) {
                        Label("Share your photo", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                    }
                }
                Spacer()
                Text(cloud.userID == nil ? "Saved on this iPhone. Sign in to send to family." : "Your photo and thank-you go to this recipe’s conversation.").font(.caption).foregroundStyle(MoroTheme.muted)
                MoroPrimaryButton(title: cloud.userID == nil ? "Keep thank-you" : "Send thank-you", action: save).disabled(sending)
            }
            .padding(24).background(MoroTheme.paper)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Close", systemImage: "xmark", action: dismiss.callAsFunction) }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { noteFocused = false } }
            }
            .task(id: selection) { await loadPhoto() }
            .alert("Couldn’t save", isPresented: errorPresented) { Button("OK") { error = nil } } message: { Text(error ?? "") }
        }
    }
    private var errorPresented: Binding<Bool> { Binding(get: { error != nil }, set: { if !$0 { error = nil } }) }
    private func loadPhoto() async {
        guard let selection else { return }
        do { photo = try await selection.loadTransferable(type: Data.self) } catch { self.error = error.localizedDescription }
    }
    private func save() {
        let message = FamilyMessage(recipeID: recipe.id, text: note.isEmpty ? "I made your recipe!" : note, photo: photo)
        context.insert(message)
        do { try context.save() } catch { self.error = error.localizedDescription; return }
        guard cloud.userID != nil else { dismiss(); return }
        sending = true
        Task { defer { sending = false }; do { try await cloud.send(message, recipe: recipe); try context.save(); dismiss() } catch { self.error = error.localizedDescription } }
    }
}
