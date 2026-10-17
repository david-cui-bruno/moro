import SwiftUI
import VisionKit

// VisionKit's document camera is a UIKit controller; this is the narrow SwiftUI bridge.
struct DocumentScanner: UIViewControllerRepresentable {
    let onScan: ([Data]) -> Void
    let onCancel: () -> Void
    let onError: (String) -> Void
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
    }
    func updateUIViewController(_ controller: VNDocumentCameraViewController, context: Context) { }
    func makeCoordinator() -> ScannerCoordinator { ScannerCoordinator(parent: self) }
}
