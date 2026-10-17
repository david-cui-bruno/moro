import SwiftUI
import Lottie

struct InstructionStageView: View {
    let step: CookingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        if Bundle.main.url(forResource: "tomato-egg-step-\(step.id + 1)", withExtension: "json") != nil {
            LottieView(animation: .named("tomato-egg-step-\(step.id + 1)"))
                .playbackMode(reduceMotion ? .paused(at: .progress(0)) : .playing(.fromProgress(0, toProgress: 1, loopMode: .loop)))
                .frame(maxWidth: .infinity, minHeight: 210, maxHeight: 260)
                .accessibilityLabel(step.title)
        } else {
            Image(systemName: step.symbol)
                .font(.system(size: 125, weight: .ultraLight))
                .foregroundStyle(MoroTheme.red)
                .frame(maxWidth: .infinity, minHeight: 210)
                .accessibilityLabel("Illustration placeholder: \(step.title)")
        }
    }
}
