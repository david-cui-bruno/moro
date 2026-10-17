import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var recipes: [Recipe]
    @Environment(CloudStore.self) private var cloud
    @State private var tab = AppTab.cookbook
    var body: some View {
        TabView(selection: $tab) {
            Tab("Cookbook", systemImage: "book", value: .cookbook) { CookbookView() }
            Tab("Inbox", systemImage: "bubble.left.and.bubble.right", value: .inbox) { InboxView() }
            Tab("You", systemImage: "person.crop.circle", value: .you) { ProfileView() }
        }
        .id(cloud.userID)
        .task { seed() }
        .task(id: cloud.userID) {
            guard cloud.userID != nil else { return }
            do { try await cloud.refresh(context: context) } catch { cloud.error = error.localizedDescription }
        }
        .onOpenURL { url in Task { await cloud.handle(url) } }
        .sheet(isPresented: Binding(get: { cloud.pendingGiftToken != nil }, set: { if !$0 { cloud.pendingGiftToken = nil } })) { AcceptGiftView() }
    }
    private func seed() {
        guard !recipes.contains(where: { $0.isSample && ($0.cloudAccountID == nil || $0.cloudAccountID == cloud.userID?.uuidString) }) else { return }
        context.insert(Recipe.sample())
    }
}
