import Foundation
import Supabase
import SwiftData
import Observation
import AuthenticationServices
import UIKit
import CryptoKit

@MainActor @Observable
final class CloudStore {
    var userID: UUID?
    var email: String?
    var busy = false
    var error: String?
    var notice: String?
    var pendingGiftToken: String?
    var gifts: [RecipeGift] = []
    var providers: Set<String> = []
    let client: SupabaseClient?
    private var listener: Task<Void, Never>?
    var configured: Bool { client != nil }
    init() {
        let info=Bundle.main.infoDictionary ?? [:]
        if let base=info["SupabaseURL"] as? String, let url=URL(string: base), url.scheme=="https", let key=info["SupabaseAnonKey"] as? String, !key.isEmpty, !key.contains("$(") {
            client=SupabaseClient(supabaseURL: url, supabaseKey: key)
        } else { client=nil }
        if let client {
            listener=Task { [weak self] in
                for await (_,session) in client.auth.authStateChanges {
                    guard !Task.isCancelled else { return }
                    self?.userID=session?.user.id; self?.email=session?.user.email
                    if session == nil { self?.gifts = [] }
                }
            }
        }
    }
    func checkProviders() async {
        guard client != nil, let base = Bundle.main.object(forInfoDictionaryKey: "SupabaseURL") as? String, let url = URL(string: base) else { return }
        do {
            let request=URLRequest(url: url.appending(path: "auth/v1/settings"))
            var r=request;r.setValue(Bundle.main.object(forInfoDictionaryKey: "SupabaseAnonKey") as? String ?? "",forHTTPHeaderField:"apikey")
            let (data,_)=try await URLSession.shared.data(for:r)
            let json=try JSONSerialization.jsonObject(with:data) as? [String:Any]
            if let external=json?["external"] as? [String:Bool] { providers=Set(external.filter(\.value).map(\.key)) }
        } catch { self.error=error.localizedDescription }
    }
    func sendLink(_ address: String) async throws {
        guard let client else { throw CloudError.unconfigured }
        try await client.auth.signInWithOTP(email: address, redirectTo: URL(string:"moro://auth/callback"))
        notice="Check your email for the sign-in link. If it contains a code, enter it below."
    }
    func verify(email: String, code: String) async throws {
        guard let client else { throw CloudError.unconfigured }
        _=try await client.auth.verifyOTP(email:email,token:code,type:.email)
    }
    func google() async throws {
        guard let client, let redirect=URL(string:"moro://auth/callback") else { throw CloudError.unconfigured }
        _=try await client.auth.signInWithOAuth(provider:.google,redirectTo:redirect)
    }
    func apple(token: String, nonce: String) async throws {
        guard let client else { throw CloudError.unconfigured }
        _=try await client.auth.signInWithIdToken(credentials:.init(provider:.apple,idToken:token,nonce:nonce))
    }
    func signOut() async throws {
        try await client?.auth.signOut(scope:.local)
        userID=nil;email=nil;gifts=[]
    }
    func handle(_ url: URL) async {
        guard url.scheme=="moro" else { return }
        if url.host=="gift", let t=URLComponents(url:url,resolvingAgainstBaseURL:false)?.queryItems?.first(where:{$0.name=="token"})?.value {
            pendingGiftToken=t;return
        }
        if url.host=="auth",url.path=="/callback" {
            do { _=try await client?.auth.session(from:url) } catch { self.error=error.localizedDescription }
        }
    }
    func publish(_ recipe: Recipe) async throws {
        guard let client, let userID else { throw CloudError.signIn }
        if let owner=recipe.cloudOwnerID,owner != userID.uuidString { throw CloudError.readonly }
        let id=recipe.remoteID.flatMap(UUID.init(uuidString:)) ?? recipe.id
        let row=RemoteRecipeRow(id:id,owner_id:userID,payload:RecipePayload(recipe:recipe))
        try await client.from("recipes").upsert(row).execute()
        recipe.remoteID=id.uuidString;recipe.cloudOwnerID=userID.uuidString;recipe.cloudAccountID=userID.uuidString
        if recipe.cloudSourcePaths.count != recipe.sourceImages.count {
            var paths:[String]=[]
            for data in recipe.sourceImages {
                guard let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 0.85) else { throw CloudError.invalidResponse }
                paths.append(try await upload(jpeg,recipeID:id,kind:"scan",mime:"image/jpeg",ext:"jpg"))
            }
            recipe.cloudSourcePaths=paths
        }
        var recordings = recipe.stepAudio
        if let data = recipe.noteAudio { recordings["intro"] = data }
        recipe.cloudAudioPaths = recipe.cloudAudioPaths.filter { recordings[$0.key] != nil }
        for (key, data) in recordings {
            let fingerprint = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            if recipe.cloudAudioPaths[key]?.contains(fingerprint) != true {
                recipe.cloudAudioPaths[key] = try await upload(data, recipeID: id, kind: "voice-" + fingerprint, mime: "audio/mp4", ext: "m4a")
            }
        }
        try await client.from("recipes").upsert(RemoteRecipeRow(id:id,owner_id:userID,payload:RecipePayload(recipe:recipe))).execute()
    }
    func refresh(context: ModelContext) async throws {
        guard let client,let userID else { return }
        let rows:[RemoteRecipeRow]=try await client.from("recipes").select().execute().value
        let local=try context.fetch(FetchDescriptor<Recipe>())
        let visible = Set(rows.map { $0.id.uuidString })
        for recipe in local where recipe.cloudAccountID == userID.uuidString && recipe.cloudOwnerID != userID.uuidString {
            if let id = recipe.remoteID, !visible.contains(id) { context.delete(recipe) }
        }
        for row in rows {
            let recipe=local.first(where:{$0.remoteID==row.id.uuidString && $0.cloudAccountID==userID.uuidString}) ?? Recipe(title:row.payload.title)
            if recipe.modelContext == nil { context.insert(recipe) }
            else if row.owner_id == userID { continue }
            recipe.remoteID=row.id.uuidString;recipe.cloudOwnerID=row.owner_id.uuidString;recipe.cloudAccountID=userID.uuidString
            let p=row.payload;recipe.title=p.title;recipe.author=p.author;recipe.ingredients=p.ingredients;recipe.equipment=p.equipment;recipe.method=p.method;recipe.originalText=p.originalText;recipe.isSample=p.isSample;recipe.sourceLanguage=p.sourceLanguage;recipe.warningText=p.warningText;recipe.translatedText=p.translatedText
            if recipe.cloudSourcePaths != p.sourcePaths {
                var images:[Data]=[]
                for path in p.sourcePaths { images.append(try await download(path)) }
                recipe.sourceImages=images;recipe.cloudSourcePaths=p.sourcePaths
            }
            for (key,path) in p.audioPaths where recipe.cloudAudioPaths[key] != path {
                let audio=try await download(path)
                if key=="intro" { recipe.noteAudio=audio } else { recipe.stepAudio[key]=audio }
            }
            if p.audioPaths["intro"] == nil { recipe.noteAudio = nil }
            recipe.stepAudio = recipe.stepAudio.filter { p.audioPaths[$0.key] != nil }
            recipe.cloudAudioPaths=p.audioPaths
        }
        gifts=try await client.from("recipe_gifts").select().execute().value
        try context.save()
    }
    func createGift(recipe: Recipe, recipient: String, message: String, audio: Data?) async throws -> CreatedGift {
        guard let client else { throw CloudError.signIn }
        try await publish(recipe)
        guard let id=recipe.remoteID else { throw CloudError.invalidResponse }
        let gift:CreatedGift=try await client.rpc("create_recipe_gift",params:["recipe":id,"recipient":recipient,"greeting":message]).execute().value
        if let audio {
            let path="gifts/\(gift.id.uuidString.lowercased())/\(UUID().uuidString).m4a"
            try await client.storage.from("recipe-media").upload(path,data:audio,options:FileOptions(cacheControl: "0", contentType:"audio/mp4"))
            try await client.rpc("set_gift_greeting",params:["gift":gift.id.uuidString,"path":path]).execute()
        }
        return gift
    }
    func acceptGift(token: String, context: ModelContext) async throws {
        guard let client, userID != nil else { throw CloudError.signIn }
        let _:UUID=try await client.rpc("accept_recipe_gift",params:["token":token]).execute().value
        try await refresh(context:context);pendingGiftToken=nil;notice="The recipe is in your cookbook."
    }
    func revoke(_ gift: RecipeGift) async throws {
        guard let client else { throw CloudError.signIn }
        try await client.rpc("revoke_recipe_gift",params:["gift":gift.id.uuidString]).execute()
        gifts.removeAll(where:{$0.id==gift.id})
    }
    func send(_ message: FamilyMessage, recipe: Recipe) async throws {
        guard let client,let userID else { throw CloudError.signIn }
        if recipe.remoteID == nil { try await publish(recipe) }
        guard let recipeID=recipe.remoteID.flatMap(UUID.init(uuidString:)) else { throw CloudError.invalidResponse }
        let photoPath=try await message.photo.mapAsync {
            guard let jpeg = UIImage(data: $0)?.jpegData(compressionQuality: 0.85) else { throw CloudError.invalidResponse }
            return try await self.upload(jpeg,recipeID:recipeID,kind:"photo",mime:"image/jpeg",ext:"jpg")
        }
        let audioPath=try await message.audio.mapAsync { try await self.upload($0,recipeID:recipeID,kind:"voice",mime:"audio/mp4",ext:"m4a") }
        let existing: [RemoteMessageRow] = try await client.from("recipe_messages").select().eq("id", value: message.id).execute().value
        if existing.isEmpty { try await client.from("recipe_messages").insert(RemoteMessageRow(id:message.id,recipe_id:recipeID,sender_id:userID,body:message.text,photo_path:photoPath,audio_path:audioPath)).execute() }
        message.remoteID=message.id.uuidString;message.cloudAccountID=userID.uuidString;message.senderID=userID.uuidString;message.isSent=true
    }
    func refreshMessages(recipe: Recipe, context: ModelContext) async throws {
        guard let client,let userID,let remote=recipe.remoteID else { return }
        let rows:[RemoteMessageRow]=try await client.from("recipe_messages").select().eq("recipe_id",value:remote).order("created_at").execute().value
        let local=try context.fetch(FetchDescriptor<FamilyMessage>())
        for row in rows where !local.contains(where:{$0.remoteID==row.id.uuidString && $0.cloudAccountID==userID.uuidString}) {
            let m=FamilyMessage(recipeID:recipe.id,text:row.body);m.remoteID=row.id.uuidString;m.cloudAccountID=userID.uuidString;m.senderID=row.sender_id.uuidString;m.isSent=true
            if let path=row.photo_path { m.photo=try await download(path) }
            if let path=row.audio_path { m.audio=try await download(path) }
            context.insert(m)
        }
        try context.save()
    }
    func upload(_ data:Data,recipeID:UUID,kind:String,mime:String,ext:String) async throws -> String {
        guard let client,let userID else { throw CloudError.signIn }
        let path="recipes/\(recipeID.uuidString.lowercased())/\(userID.uuidString.lowercased())/\(kind)-\(UUID().uuidString).\(ext)"
        try await client.storage.from("recipe-media").upload(path,data:data,options:FileOptions(cacheControl: "0", contentType:mime));return path
    }
    func download(_ path:String) async throws -> Data {
        guard let client else { throw CloudError.signIn }
        return try await client.storage.from("recipe-media").download(path:path, cacheNonce: UUID().uuidString)
    }
}
