import SwiftUI

struct CookingStepContent: View {
    let step: CookingStep
    var hasFamilyNote = false
    var audio: Data? = nil
    @Bindable var session: CookingSession
    @Binding var showNote: Bool
    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 60)
            InstructionStageView(step: step)
            Text("Motion illustration coming from your designer")
                .font(.caption).foregroundStyle(MoroTheme.muted)
            Spacer(minLength: 35)
            Text(step.title).font(MoroTheme.title()).multilineTextAlignment(.center)
            if hasFamilyNote && step.id == 4 {
                Text("Add oil and tomatoes. Stir in [Mom’s squeeze of ketchup](moro://family-note) and a splash of water.")
                    .environment(\.openURL, OpenURLAction { _ in showNote = true; return .handled })
                    .multilineTextAlignment(.center).lineSpacing(5)
            } else {
                Text(step.instruction).multilineTextAlignment(.center).lineSpacing(5)
            }
            if let audio { AudioNotePlayer(data: audio, title: "Family guidance") }
            if step.duration > 0 {
                Button(action: toggleTimer) {
                    HStack(spacing: 20) {
                        Text(session.remaining > 0 ? session.clock : "\(step.duration / 60) min")
                            .font(MoroTheme.title(36)).monospacedDigit()
                        Image(systemName: session.running ? "pause.fill" : "play.fill")
                            .frame(width: 44, height: 44).foregroundStyle(MoroTheme.paper).background(MoroTheme.red, in: .circle)
                    }.frame(maxWidth: .infinity, minHeight: 65)
                }
                .accessibilityLabel(session.running ? "Pause timer" : "Start timer")
                .accessibilityIdentifier("cooking-timer")
            }
        }.padding(.horizontal, 26).padding(.bottom, 12)
    }
    private func toggleTimer() { session.toggle(duration: step.duration) }
}
