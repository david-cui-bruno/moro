import SwiftUI
import SwiftData

struct ConversationView: View {
    let recipe: Recipe
    @Environment(\.modelContext) private var context
    @Query(sort: \FamilyMessage.createdAt) private var messages: [FamilyMessage]
    @Environment(CloudStore.self) private var cloud
    @State private var sending = false
    @State private var text = ""
    @State private var error: String?
    var body: some View {
        VStack(spacing: 0) {
            Text(recipe.title).font(.subheadline).padding(16).frame(maxWidth: .infinity).background(.white.opacity(0.3))
            ScrollView {
                LazyVStack(alignment: .trailing, spacing: 18) {
                    Text(cloud.userID == nil ? "Sign in to send messages. Drafts stay on this iPhone." : "Messages are shared with people who have this recipe.").font(.caption).foregroundStyle(MoroTheme.muted).frame(maxWidth: .infinity)
                    ForEach(messages.filter { $0.recipeID == recipe.id }) { message in
                        VStack(alignment: .leading, spacing: 12) {
                            if let photo = message.photo, let image = UIImage(data: photo) {
                                Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 220).clipShape(.rect(cornerRadius: 12))
                            }
                            Text(message.text)
                            Text(message.isSent ? "Sent" : "On this iPhone").font(.caption).foregroundStyle(MoroTheme.muted)
                            if !message.isSent && cloud.userID != nil {
                                Button("Send saved message") { Task { do { try await cloud.send(message, recipe: recipe); try context.save() } catch { self.error = error.localizedDescription } } }
                            }
                            if let audio = message.audio { AudioNotePlayer(data: audio, title: "Voice message") }
                        }.padding(16).background(.white.opacity(0.5), in: .rect(cornerRadius: 16))
                    }
                }.padding(24)
            }
            HStack {
                TextField("Ask about this recipe…", text: $text, axis: .vertical).lineLimit(1...4)
                Button("Send message", systemImage: "arrow.up", action: send)
                    .labelStyle(.iconOnly).frame(width: 44, height: 44).background(MoroTheme.red, in: .circle).foregroundStyle(MoroTheme.paper)
                    .disabled(sending || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }.padding(20)
        }
         .task {
            while !Task.isCancelled {
                do { try await cloud.refreshMessages(recipe: recipe, context: context); try await Task.sleep(for: .seconds(10)) }
                catch is CancellationError { return }
                catch { self.error = error.localizedDescription; return }
            }
        }
        .background(MoroTheme.paper).navigationTitle(recipe.author).navigationBarTitleDisplayMode(.inline)
        .alert("Couldn’t save message", isPresented: errorPresented) { Button("OK") { error = nil } } message: { Text(error ?? "") }
    }
    private var errorPresented: Binding<Bool> { Binding(get: { error != nil }, set: { if !$0 { error = nil } }) }
    private func send() {
        let message = FamilyMessage(recipeID: recipe.id, text: text)
        context.insert(message)
        do { try context.save(); text = "" } catch { self.error = error.localizedDescription; return }
        guard cloud.userID != nil else { return }
        sending = true
        Task { defer { sending = false }; do { try await cloud.send(message, recipe: recipe); try context.save() } catch { self.error = error.localizedDescription } }
    }
}
