import SwiftUI

struct RecipeDetailView: View {
    @Bindable var recipe: Recipe
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CloudStore.self) private var cloud
    @State private var sharing = false
    @State private var section = RecipeSection.recipe
    @State private var cooking = false
    @State private var message = false
    @State private var editing = false
    var body: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .vertical) {
                RecipeOverviewContent(recipe: recipe, section: $section)
                ScrollView { RecipeOverviewContent(recipe: recipe, section: $section) }
            }
            Spacer(minLength: 8)
            VStack(spacing: 14) {
                Button { message = true } label: {
                    Label("Ask \(recipe.author) about this recipe", systemImage: "bubble.left")
                        .font(.subheadline).frame(maxWidth: .infinity, minHeight: 46)
                        .overlay(Capsule().strokeBorder(MoroTheme.ink.opacity(0.18)))
                }
                MoroPrimaryButton(title: "Start cooking", action: startCooking)
                    .disabled(recipe.steps.isEmpty)
                    .accessibilityIdentifier("start-cooking")
            }.padding(.horizontal, 24).padding(.bottom, 16)
        }
        .background(MoroTheme.paper)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button(recipe.saved ? "Unsave recipe" : "Save recipe", systemImage: recipe.saved ? "bookmark.fill" : "bookmark") { recipe.saved.toggle() }
                if recipe.cloudOwnerID == nil || recipe.cloudOwnerID == cloud.userID?.uuidString {
                    Button("Edit recipe", systemImage: "square.and.pencil") { editing = true }
                    Button("Gift recipe", systemImage: "gift") { sharing = true }
                }
            }
        }
        .sheet(isPresented: $sharing) { ShareRecipeView(recipe: recipe) }
        .fullScreenCover(isPresented: $cooking) { CookingView(recipe: recipe) }
        .sheet(isPresented: $message) { NavigationStack { ConversationView(recipe: recipe) } }
        .sheet(isPresented: $editing) { NavigationStack { ImportReviewView(recipe: recipe) } }
    }
    private func startCooking() { cooking = true }
}
