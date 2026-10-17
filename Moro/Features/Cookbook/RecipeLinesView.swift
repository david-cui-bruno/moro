import SwiftUI

struct RecipeLinesView: View {
    let text: String
    let symbol: String
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(text.split(whereSeparator: \.isNewline).enumerated()), id: \.offset) { item in
                HStack(alignment: .top, spacing: 16) {
                    Image(systemName: symbol).foregroundStyle(MoroTheme.red).frame(width: 24)
                    Text(String(item.element)).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if text.isEmpty { Text("Not added yet").foregroundStyle(MoroTheme.muted) }
        }
    }
}
