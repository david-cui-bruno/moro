import SwiftUI

struct AudioNoteControl: View {
    let title:String
    @Binding var data:Data?
    var limit:TimeInterval=15
    @State private var audio=AudioNoteSession()
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack(spacing:14) {
                if let data {
                    Button(audio.playing ? "Pause message" : "Play message",systemImage:audio.playing ? "pause.fill" : "play.fill") { audio.toggle(data) }
                        .labelStyle(.iconOnly).frame(width:44,height:44).background(MoroTheme.red,in:.circle).foregroundStyle(MoroTheme.paper)
                }
                VStack(alignment:.leading,spacing:5) {
                    Text(title).font(.subheadline.weight(.medium))
                    if audio.recording { Text("Recording · \(Int(audio.elapsed))s").font(.caption).foregroundStyle(MoroTheme.red) }
                    else { Text(data == nil ? "Up to \(Int(limit)) seconds" : "Your recording").font(.caption).foregroundStyle(MoroTheme.muted) }
                }
                Spacer()
                Button(audio.recording ? "Stop" : data == nil ? "Record" : "Re-record",systemImage:audio.recording ? "stop.circle" : "mic") { Task { if audio.recording { audio.end() } else { await audio.begin(limit:limit) } } }
                    .font(.subheadline).frame(minHeight:44)
            }
            if let error=audio.error { Text(error).font(.footnote).foregroundStyle(MoroTheme.red) }
        }
        .task { while !Task.isCancelled { audio.tick();do {try await Task.sleep(for:.milliseconds(200))}catch{return} } }
        .onChange(of:audio.clip) { _,clip in if let clip { data=clip } }
        .onDisappear { if audio.recording { audio.end();data=audio.clip };audio.stopPlayback() }
    }
}
