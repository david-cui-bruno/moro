import SwiftUI
import SwiftData

struct ConversationView: View {
    let recipe: Recipe
    @Environment(\.modelContext) private var context
    @Query(sort: \FamilyMessage.createdAt) private var messages: [FamilyMessage]
    @State private var text = ""
    @State private var error: String?
    var body: some View {
        VStack(spacing: 0) {
            Text(recipe.title).font(.subheadline).padding(16).frame(maxWidth: .infinity).background(.white.opacity(0.3))
            ScrollView {
                LazyVStack(alignment: .trailing, spacing: 18) {
                    Text("Local conversation preview · family delivery isn’t connected.").font(.caption).foregroundStyle(MoroTheme.muted).frame(maxWidth: .infinity)
                    ForEach(messages.filter { $0.recipeID == recipe.id }) { message in
                        VStack(alignment: .leading, spacing: 12) {
                            if let photo = message.photo, let image = UIImage(data: photo) {
                                Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 220).clipShape(.rect(cornerRadius: 12))
                            }
                            Text(message.text)
                        }.padding(16).background(.white.opacity(0.5), in: .rect(cornerRadius: 16))
                    }
                }.padding(24)
            }
            HStack {
                TextField("Ask about this recipe…", text: $text, axis: .vertical).lineLimit(1...4)
                Button("Keep message", systemImage: "arrow.up", action: send)
                    .labelStyle(.iconOnly).frame(width: 44, height: 44).background(MoroTheme.red, in: .circle).foregroundStyle(MoroTheme.paper)
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }.padding(20)
        }
        .background(MoroTheme.paper).navigationTitle(recipe.author).navigationBarTitleDisplayMode(.inline)
        .alert("Couldn’t save message", isPresented: errorPresented) { Button("OK") { error = nil } } message: { Text(error ?? "") }
    }
    private var errorPresented: Binding<Bool> { Binding(get: { error != nil }, set: { if !$0 { error = nil } }) }
    private func send() {
        context.insert(FamilyMessage(recipeID: recipe.id, text: text))
        do { try context.save(); text = "" } catch { self.error = error.localizedDescription }
    }
}
