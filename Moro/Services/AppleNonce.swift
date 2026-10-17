import Foundation
import CryptoKit
import Security

enum AppleNonce {
    static func make() throws -> String {
        var bytes=[UInt8](repeating:0,count:32)
        guard SecRandomCopyBytes(kSecRandomDefault,bytes.count,&bytes)==errSecSuccess else { throw CloudError.invalidResponse }
        return Data(bytes).base64EncodedString()
    }
    static func hash(_ nonce:String)->String { SHA256.hash(data:Data(nonce.utf8)).map { String($0,radix:16).count==1 ? "0"+String($0,radix:16) : String($0,radix:16) }.joined() }
}
