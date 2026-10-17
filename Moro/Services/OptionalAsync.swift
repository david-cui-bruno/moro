import Foundation

extension Optional where Wrapped == Data {
    @MainActor func mapAsync<T>(_ transform: (Data) async throws -> T) async rethrows -> T? {
        if let self { return try await transform(self) };return nil
    }
}
