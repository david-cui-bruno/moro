import SwiftUI

struct CookingView: View {
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var session = CookingSession()
    @State private var finished = false
    @State private var showNote = false
    var current: CookingStep { recipe.steps[session.index] }
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                ForEach(recipe.steps) { item in
                    Capsule().fill(item.id <= session.index ? MoroTheme.red : MoroTheme.ink.opacity(0.12)).frame(height: 3)
                }
                Button("Leave cooking", systemImage: "xmark", action: dismiss.callAsFunction)
                    .labelStyle(.iconOnly).frame(width: 44, height: 44)
            }.padding(.horizontal, 20)
            ViewThatFits(in: .vertical) {
                CookingStepContent(step: current, hasFamilyNote: recipe.isSample, audio: recipe.stepAudio[String(session.index)], session: session, showNote: $showNote)
                ScrollView { CookingStepContent(step: current, hasFamilyNote: recipe.isSample, audio: recipe.stepAudio[String(session.index)], session: session, showNote: $showNote) }
            }
            Spacer(minLength: 0)
            HStack {
                Button(session.index == 0 ? "Recipe" : "Previous", systemImage: "chevron.left", action: previous)
                    .font(.subheadline).frame(minHeight: 52)
                Spacer()
                Text("\(session.index + 1) / \(recipe.steps.count)").font(.subheadline).foregroundStyle(MoroTheme.muted)
                Spacer()
                Button(current.id == recipe.steps.last?.id ? "Finish cooking" : "Next step", systemImage: "chevron.right", action: next)
                    .labelStyle(.iconOnly).frame(width: 56, height: 56)
                    .foregroundStyle(MoroTheme.paper).background(MoroTheme.red, in: .circle)
                    .accessibilityIdentifier("next-step")
            }.padding(.horizontal, 26).padding(.vertical, 20)
        }
        .background(MoroTheme.paper)
        .task { await updateTimer() }
        .onDisappear { session.resetTimer() }
        .alert("Mom’s little extra", isPresented: $showNote) {
            Button("Got it", role: .cancel) { }
        } message: { Text("Just a squeeze of ketchup. Keep it saucy for the rice. Sample family note.") }
        .fullScreenCover(isPresented: $finished, onDismiss: dismiss.callAsFunction) { FinishView(recipe: recipe) }
    }
    private func previous() { if session.index == 0 { dismiss() } else { session.move(-1) } }
    private func next() { if session.index + 1 == recipe.steps.count { session.resetTimer(); finished = true } else { session.move(1) } }
    private func updateTimer() async {
        while !Task.isCancelled {
            session.tick()
            do { try await Task.sleep(for: .milliseconds(250)) } catch { return }
        }
    }
}
