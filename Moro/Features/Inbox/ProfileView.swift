import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Image(systemName: "person.crop.circle").font(.system(size: 70, weight: .ultraLight)).foregroundStyle(MoroTheme.red)
                Text("Your kitchen").font(MoroTheme.title(34))
                Text("Your recipes and drafts are stored on this iPhone.")
                    .foregroundStyle(MoroTheme.muted).multilineTextAlignment(.center)
                Text("Accounts, invitations, translations and cloud imports are next. No cloud connection is active in this build.")
                    .font(.footnote).foregroundStyle(MoroTheme.muted).multilineTextAlignment(.center)
                Spacer()
            }.padding(32).padding(.top, 50).frame(maxWidth: .infinity).background(MoroTheme.paper)
                .navigationTitle("You").navigationBarTitleDisplayMode(.inline)
        }
    }
}
