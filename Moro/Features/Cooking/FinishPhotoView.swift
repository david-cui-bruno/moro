import SwiftUI

struct FinishPhotoView: View {
    let photo: Data?
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16).fill(MoroTheme.ink.opacity(0.05))
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFit().clipShape(.rect(cornerRadius: 16))
            } else {
                Label("Add your photo", systemImage: "camera")
            }
        }.frame(maxWidth: .infinity).frame(minHeight: 200, maxHeight: 330)
    }
}
