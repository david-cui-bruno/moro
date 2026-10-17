import Foundation
import Observation

@MainActor @Observable
final class CookingSession {
    var index = 0
    var remaining = 0
    var running = false
    private var deadline: Date?

    func toggle(duration: Int) {
        if running { tick(); running = false; deadline = nil }
        else {
            if remaining == 0 { remaining = duration }
            deadline = .now.addingTimeInterval(TimeInterval(remaining))
            running = true
        }
    }
    func tick() {
        guard running, let deadline else { return }
        remaining = max(0, Int(ceil(deadline.timeIntervalSinceNow)))
        if remaining == 0 { running = false; self.deadline = nil }
    }
    func move(_ delta: Int) {
        index += delta
        resetTimer()
    }
    func resetTimer() { running = false; remaining = 0; deadline = nil }
    var clock: String { "\(remaining / 60):\((remaining % 60).formatted(.number.precision(.integerLength(2))))" }
}
