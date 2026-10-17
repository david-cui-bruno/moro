import SwiftUI
import SwiftData

struct CookbookView: View {
    @Environment(CloudStore.self) private var cloud
    @Query(sort: \Recipe.createdAt) private var recipes: [Recipe]
    @State private var search = ""
    @State private var showImport = false
    @State private var showGift = false
    var matching: [Recipe] {
        recipes.filter { ($0.cloudAccountID == nil || $0.cloudAccountID == cloud.userID?.uuidString) && !$0.isDraft && (search.isEmpty || $0.title.localizedStandardContains(search)) }
    }
    private var drafts: [Recipe] {
        recipes.filter { $0.isDraft && ($0.cloudAccountID == nil || $0.cloudAccountID == cloud.userID?.uuidString) }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                        TextField("Search recipes", text: $search)
                            .accessibilityIdentifier("recipe-search")
                    }
                    .padding(14)
                    .background(.white.opacity(0.5), in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(MoroTheme.ink.opacity(0.15)))
                    .padding(.horizontal, 24)
                    Text("All recipes").font(.subheadline.weight(.semibold)).padding(.horizontal, 24)
                    ForEach(matching.map { CookbookEntry(recipe: $0, draft: false) }) { entry in
                        let recipe = entry.recipe
                        NavigationLink(value: recipe.id) { RecipeCardView(recipe: recipe) }
                            .buttonStyle(.plain)
                    }
                    if matching.isEmpty { ContentUnavailableView.search(text: search) }
                    if let sample = recipes.first(where: { $0.isSample && ($0.cloudAccountID == nil || $0.cloudAccountID == cloud.userID?.uuidString) }) {
                        Button { showGift = true } label: {
                            Label("Mom sent you something", systemImage: "envelope")
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(24)
                        }
                        .fullScreenCover(isPresented: $showGift) { GiftView(recipe: sample) }
                    }
                    if !drafts.isEmpty {
                        Text("Drafts").font(.headline).padding(.horizontal, 24)
                        ForEach(drafts.map { CookbookEntry(recipe: $0, draft: true) }) { entry in
                            let draft = entry.recipe
                            NavigationLink(value: draft.id) { Label(draft.title, systemImage: "doc.text").padding(.horizontal, 24) }
                        }
                    }
                }.padding(.vertical, 18)
            }
            .background(MoroTheme.paper)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 8) {
                        Image("MoroSeal").resizable().scaledToFit().frame(width: 29, height: 31)
                        Text("moro").font(MoroTheme.title(25))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showImport = true } label: { Text("＋ Add recipe").font(.subheadline).fixedSize() }
                        .accessibilityIdentifier("add-recipe")
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let recipe = recipes.first(where: { $0.id == id }) {
                    if recipe.isDraft { ImportReviewView(recipe: recipe) } else { RecipeDetailView(recipe: recipe) }
                }
            }
            .sheet(isPresented: $showImport) { ImportRecipeView() }
        }
    }
}
