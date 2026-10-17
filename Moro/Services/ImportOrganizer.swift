import Foundation
import UIKit

struct OrganizedRecipe: Decodable, Sendable {
    let title: String
    let author: String
    let ingredients: [String]
    let equipment: [String]
    let steps: [String]
    let sourceLanguage: String
    let warnings: [String]
    let translation: String
}

@MainActor
enum ImportOrganizer {
    static func organize(_ recipe: Recipe, cloud: CloudStore, translation: String) async throws -> OrganizedRecipe {
        guard let client = cloud.client, cloud.userID != nil else { throw CloudError.signIn }
        guard let base = Bundle.main.object(forInfoDictionaryKey: "ImportAPIURL") as? String,
              let url = URL(string: base + "/organize"), url.scheme == "https" else { throw CloudError.importUnavailable }
        let session = try await client.auth.session
        let images = try recipe.sourceImages.map { data -> [String: String] in
            guard let image = UIImage(data: data) else { throw CloudError.invalidResponse }
            let scale = min(1, 1600 / max(image.size.width, image.size.height))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let format = UIGraphicsImageRendererFormat(); format.scale = 1
            let normalized = UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
            return ["mime": "image/jpeg", "data": normalized.base64EncodedString()]
        }
        var request = URLRequest(url: url); request.httpMethod = "POST"; request.timeoutInterval = 120
        request.setValue("Bearer \(session.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: ["text": recipe.originalText, "images": images, "translateTo": translation])
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            let message = (try? JSONSerialization.jsonObject(with: data) as? [String: String])?["error"] ?? "Cloud import failed. Your source is still here."
            throw NSError(domain: "MoroImport", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
        }
        return try JSONDecoder().decode(OrganizedRecipe.self, from: data)
    }
}
