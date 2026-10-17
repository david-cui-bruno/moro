import SwiftUI

struct AudioNotePlayer: View {
    let data:Data
    let title:String
    var autoplay = false
    @State private var audio=AudioNoteSession()
    var body: some View {
        Button(action:toggle) {
            HStack(spacing:12) {
                Image(systemName:audio.playing ? "pause.circle.fill" : "play.circle.fill").font(.title)
                Text(title).font(.subheadline)
                Spacer()
            }.frame(minHeight:44)
        }
        .task { if autoplay { audio.toggle(data) }; while !Task.isCancelled { audio.tick();do {try await Task.sleep(for:.milliseconds(200))}catch{return} } }
        .onDisappear { audio.stopPlayback() }
        .accessibilityLabel(audio.playing ? "Pause \(title)" : "Play \(title)")
    }
    private func toggle(){audio.toggle(data)}
}
