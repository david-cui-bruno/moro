import SwiftUI
import AuthenticationServices

struct AccountView: View {
    @Environment(CloudStore.self) private var cloud
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: AccountField?
    @State private var address=""
    @State private var code=""
    @State private var nonce=""
    @State private var busy=false
    var body: some View {
        NavigationStack {
        ScrollView {
        VStack(alignment:.leading,spacing:20) {
            HStack { Spacer(); Button("Close") { dismiss() } }
            Text("Your family’s\nkitchen, together.").font(MoroTheme.title(30))
            if cloud.providers.contains("apple") {
                SignInWithAppleButton(.signIn,onRequest:prepareApple,onCompletion:completeApple).frame(height:50).signInWithAppleButtonStyle(.black)
            }
            if cloud.providers.contains("google") {
                Button("Continue with Google") { perform { try await cloud.google() } }.buttonStyle(.bordered).frame(minHeight:44)
            }
            if cloud.userID != nil {
                Text(cloud.email ?? "Signed in")
                Button("Sign out") { perform { try await cloud.signOut() } }
            }
            TextField("Email address",text:$address).focused($focused, equals: .email).keyboardType(.emailAddress).textContentType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled().padding(14).background(.white.opacity(0.5),in:.rect(cornerRadius:10))
            MoroPrimaryButton(title:"Email me a sign-in link") { perform { try await cloud.sendLink(address) } }.disabled(address.isEmpty||busy)
            TextField("Email code (if provided)",text:$code).focused($focused, equals: .code).textContentType(.oneTimeCode).keyboardType(.numberPad)
            Button("Verify code") { perform { try await cloud.verify(email:address,code:code) } }.disabled(code.isEmpty||busy).frame(minHeight:44)
            if let notice=cloud.notice { Text(notice).font(.footnote) }
            if let error=cloud.error { Text(error).font(.footnote).foregroundStyle(MoroTheme.red) }
            Text("Your offline cookbook stays available without an account.").font(.footnote).foregroundStyle(MoroTheme.muted)
        }
        .padding(28).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).background(MoroTheme.paper)
        }
        .background(MoroTheme.paper)
        .scrollDismissesKeyboard(.interactively)
        .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { focused = nil }.accessibilityIdentifier("account-keyboard-done") } }
        .task { await cloud.checkProviders() }
        }
    }
    private func prepareApple(_ request:ASAuthorizationAppleIDRequest) {
        do { nonce=try AppleNonce.make();request.nonce=AppleNonce.hash(nonce);request.requestedScopes=[.email,.fullName] }
        catch { cloud.error=error.localizedDescription }
    }
    private func completeApple(_ result:Result<ASAuthorization,Error>) {
        perform {
            let authorization=try result.get()
            guard let credential=authorization.credential as? ASAuthorizationAppleIDCredential,let data=credential.identityToken,let token=String(data:data,encoding:.utf8),!nonce.isEmpty else { throw CloudError.invalidResponse }
            try await cloud.apple(token:token,nonce:nonce)
        }
    }
    private func perform(_ operation:@escaping @MainActor () async throws -> Void) {
        guard !busy else{return};focused=nil;busy=true;cloud.error=nil
        Task { defer {busy=false};do{try await operation()}catch{cloud.error=error.localizedDescription} }
    }
}
