import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var recipes: [Recipe]
    @State private var tab = AppTab.cookbook
    var body: some View {
        TabView(selection: $tab) {
            Tab("Cookbook", systemImage: "book", value: .cookbook) { CookbookView() }
            Tab("Inbox", systemImage: "bubble.left.and.bubble.right", value: .inbox) { InboxView() }
            Tab("You", systemImage: "person.crop.circle", value: .you) { ProfileView() }
        }
        .task { seed() }
    }
    private func seed() {
        guard recipes.isEmpty else { return }
        context.insert(Recipe.sample())
    }
}
