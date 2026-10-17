import SwiftUI
import SwiftData

struct AcceptGiftView: View {
    @Environment(CloudStore.self) private var cloud
    @Environment(\.modelContext) private var context
    @State private var account = false
    @State private var busy=false
    @State private var error:String?
    var body: some View {
        VStack(spacing:24) {
            Image(systemName:"envelope").font(.system(size:90,weight:.ultraLight)).foregroundStyle(MoroTheme.red)
            Text("A recipe\nwaiting for you.").font(MoroTheme.title(32)).multilineTextAlignment(.center)
            if cloud.userID==nil { Button("Sign in to open your gift") { account = true } }
            MoroPrimaryButton(title:"Accept recipe",action:accept).disabled(cloud.userID==nil||busy)
            Button("Not now") {cloud.pendingGiftToken=nil}
            if let error {Text(error).font(.footnote).foregroundStyle(MoroTheme.red)}
        }.sheet(isPresented: $account) { AccountView() }.padding(30).frame(maxWidth:.infinity,maxHeight:.infinity).background(MoroTheme.paper)
    }
    private func accept(){
        guard let token=cloud.pendingGiftToken else{return};busy=true
        Task {defer{busy=false};do{try await cloud.acceptGift(token:token,context:context)}catch{self.error=error.localizedDescription}}
    }
}
