import SwiftUI
import UIKit

struct ShareRecipeView: View {
    let recipe:Recipe
    @Environment(CloudStore.self) private var cloud
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: GiftEditorField?
    @State private var recipient=""
    @State private var greeting=""
    @State private var audio:Data?
    @State private var gift:CreatedGift?
    @State private var copied = false
    @State private var busy=false
    @State private var error:String?
    var body: some View {
        NavigationStack {
            Form {
                Section { Text(recipe.title).font(MoroTheme.title(26)) }
                Section("Who is it for?") {
                    TextField("Recipient email (optional)",text:$recipient).focused($focused, equals: .recipient).keyboardType(.emailAddress).textContentType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("With an email, only that verified account can accept. Otherwise, the first signed-in person with the link can accept.").font(.footnote)
                }
                .disabled(busy || gift != nil)
                Section("A personal hello") {
                    TextField("A note for them",text:$greeting,axis:.vertical).focused($focused, equals: .greeting).lineLimit(3...6)
                    AudioNoteControl(title:"Opening greeting",data:$audio)
                    Text("This greeting is private to this gift. The link expires in seven days.").font(.footnote)
                }
                .disabled(busy || gift != nil)
                if let gift,let url=gift.url {
                    Section {
                        ShareLink(item:url) { Label("Share invitation",systemImage:"square.and.arrow.up") }
                        Button(copied ? "Link copied" : "Copy invitation link", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = url.absoluteString
                            copied = true
                        }
                    }
                    Text("They’ll need Moro installed to open this invitation.").font(.footnote)
                } else {
                    Section { Button(busy ? "Preparing…" : "Create gift link",action:create).disabled(busy||cloud.userID==nil) }
                }
                if cloud.userID==nil { Text("Sign in on the You tab first.") }
                if let error { Text(error).foregroundStyle(MoroTheme.red) }
            }.scrollContentBackground(.hidden).background(MoroTheme.paper)
            .navigationTitle("Gift a recipe").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focused = nil }.accessibilityIdentifier("gift-keyboard-done") }
                ToolbarItem(placement:.topBarTrailing) { Button("Done",action:dismiss.callAsFunction) } }
        }
    }
    private func create() {
        focused=nil;busy=true;error=nil
        Task {defer{busy=false};do{gift=try await cloud.createGift(recipe:recipe,recipient:recipient,message:greeting,audio:audio)}catch{self.error=error.localizedDescription}}
    }
}
