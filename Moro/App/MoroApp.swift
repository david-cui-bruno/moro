import SwiftUI
import SwiftData

@main
struct MoroApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(MoroTheme.red)
                .foregroundStyle(MoroTheme.ink)
                .preferredColorScheme(.light)
        }
        .modelContainer(for: [Recipe.self, FamilyMessage.self])
    }
}
