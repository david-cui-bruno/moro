import SwiftUI
import SwiftData

@main
struct MoroApp: App {
    @State private var cloud = CloudStore()
    var body: some Scene {
        WindowGroup {
            RootView().environment(cloud)
                .tint(MoroTheme.red)
                .foregroundStyle(MoroTheme.ink)
                .preferredColorScheme(.light)
        }
        .modelContainer(for: [Recipe.self, FamilyMessage.self])
    }
}
