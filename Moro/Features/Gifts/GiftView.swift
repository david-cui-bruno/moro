import SwiftUI

struct GiftView: View {
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss
    @State private var opened = false
    var body: some View {
        NavigationStack {
            VStack(spacing: 36) {
                Spacer()
                Text("From \(recipe.author)").font(.body).foregroundStyle(MoroTheme.muted)
                ZStack {
                    RoundedRectangle(cornerRadius: 4).fill(Color(red: 0.87, green: 0.81, blue: 0.70)).frame(height: 185)
                    Image(systemName: "envelope").font(.system(size: 130, weight: .ultraLight)).foregroundStyle(MoroTheme.ink.opacity(0.3))
                    Image("MoroSeal").resizable().scaledToFit().frame(width: 45, height: 45)
                }.rotationEffect(.degrees(-4)).padding(.horizontal, 18).accessibilityHidden(true)
                Text("A little\ntaste of home.").font(MoroTheme.title(36)).multilineTextAlignment(.center)
                Spacer()
                MoroPrimaryButton(title: "Open your recipe") { opened = true }
            }
            .padding(28).background(MoroTheme.paper)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Close", systemImage: "xmark", action: dismiss.callAsFunction) } }
            .navigationDestination(isPresented: $opened) { RecipeDetailView(recipe: recipe) }
        }
    }
}
