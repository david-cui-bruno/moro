import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(CloudStore.self) private var cloud
    @Environment(\.modelContext) private var context
    @State private var account = false
    @State private var syncing = false
    private var activeGifts: [RecipeGift] {
        cloud.gifts.filter { $0.sender_id == cloud.userID && $0.revoked_at == nil }
    }
    var body: some View {
        NavigationStack {
            List {
                Section("Your kitchen") {
                    Button(cloud.email ?? "Sign in to share recipes") { account = true }
                    Text("Recipes can stay on this iPhone. Sharing and cloud imports require an account.").font(.footnote)
                    if cloud.userID != nil {
                        Button(syncing ? "Syncing…" : "Refresh shared recipes") {
                            Task { syncing = true; defer { syncing = false }; do { try await cloud.refresh(context: context) } catch { cloud.error = error.localizedDescription } }
                        }.disabled(syncing)
                    }
                }
                if !activeGifts.isEmpty {
                    Section("Recipe invitations") {
                        ForEach(activeGifts) { gift in
                            VStack(alignment: .leading) {
                                Text(gift.recipient_email ?? "Invitation link")
                                Button("Revoke access", role: .destructive) { Task { do { try await cloud.revoke(gift) } catch { cloud.error = error.localizedDescription } } }
                            }
                        }
                    }
                }
                if let error = cloud.error { Text(error).foregroundStyle(.red) }
                if let notice = cloud.notice { Text(notice) }
            }
            .scrollContentBackground(.hidden).background(MoroTheme.paper)
            .navigationTitle("You")
            .sheet(isPresented: $account) { AccountView() }
        }
    }
}
