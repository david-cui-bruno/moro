import SwiftUI

struct MoroPrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .font(.body.weight(.medium))
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(MoroTheme.paper)
            .background(MoroTheme.red, in: .capsule)
        }
        .buttonStyle(.plain)
    }
}
