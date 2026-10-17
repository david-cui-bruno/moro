import SwiftUI

struct SharedGiftView: View {
    let gift:RecipeGift
    @Environment(CloudStore.self) private var cloud
    @Environment(\.dismiss) private var dismiss
    @State private var audio:Data?
    @State private var error:String?
    @State private var opened=false
    @State private var loading = true
    var body: some View {
        NavigationStack {
            VStack(spacing:30) {
                Spacer()
                Image(systemName:opened ? "envelope.open" : "envelope").font(.system(size:90,weight:.ultraLight)).foregroundStyle(MoroTheme.red)
                if opened {
                    Text(gift.message.isEmpty ? "A recipe, just for you." : gift.message).font(MoroTheme.title(26)).multilineTextAlignment(.center)
                    if let audio { AudioNotePlayer(data:audio,title:"Your personal greeting", autoplay: true) }
                    Text("The recipe is in your cookbook.").foregroundStyle(MoroTheme.muted)
                } else {
                    MoroPrimaryButton(title:"Open your gift") { opened=true }.disabled(loading)
                }
                if let error {Text(error).font(.footnote).foregroundStyle(MoroTheme.red)}
                Spacer()
                Button("Back to inbox",action:dismiss.callAsFunction)
            }.padding(28).background(MoroTheme.paper)
            .task { defer { loading = false }; if let path=gift.greeting_path { do{audio=try await cloud.download(path)}catch{self.error=error.localizedDescription} } }

        }
    }
}
