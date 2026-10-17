import Foundation
import Vision
import ImageIO

enum TextRecognitionError: LocalizedError {
    case unreadableImage, noText
    var errorDescription: String? {
        switch self {
        case .unreadableImage: "This image couldn’t be opened. Try another photo."
        case .noText: "No text was found. Try better lighting, a closer photo, or paste the recipe instead."
        }
    }
}

actor TextRecognizer {
    func recognize(images: [Data]) throws -> String {
        var pages: [String] = []
        for data in images {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.automaticallyDetectsLanguage = true
            let supported = try request.supportedRecognitionLanguages()
            request.recognitionLanguages = ["en-US", "zh-Hans", "zh-Hant"].filter { supported.contains($0) }
            let handler = VNImageRequestHandler(data: data)
            try handler.perform([request])
            let text = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
            if !text.isEmpty { pages.append(text) }
        }
        guard !pages.isEmpty else { throw TextRecognitionError.noText }
        return pages.joined(separator: "\n\n— Next page —\n\n")
    }
}
