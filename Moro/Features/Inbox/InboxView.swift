import SwiftUI
import SwiftData

struct InboxView: View {
    @Query private var recipes: [Recipe]
    var body: some View {
        NavigationStack {
            List {
                ForEach(recipes.filter { !$0.isDraft }) { recipe in
                    NavigationLink(value: recipe.id) {
                        HStack(spacing: 16) {
                            Text(String(recipe.author.prefix(1))).font(MoroTheme.title(23)).frame(width: 48, height: 48).background(MoroTheme.ink.opacity(0.07), in: .circle)
                            VStack(alignment: .leading, spacing: 8) {
                                Text(recipe.author).font(.headline)
                                Text(recipe.title).font(.subheadline).foregroundStyle(MoroTheme.muted)
                            }
                        }.padding(.vertical, 12)
                    }.listRowBackground(MoroTheme.paper)
                }
            }
            .scrollContentBackground(.hidden).background(MoroTheme.paper)
            .navigationTitle("Inbox")
            .navigationDestination(for: UUID.self) { id in
                if let recipe = recipes.first(where: { $0.id == id }) { ConversationView(recipe: recipe) }
            }
        }
    }
}
