// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

/// What ran, in order; a run of the renderer closes one group and keeps what it drew with.
private final class Journal: @unchecked Sendable {
    struct Frame {
        let date: Date
        let value: Double
        let events: String
    }
    private let lock = ProbeLock()
    private var pending: [String] = []
    private var stored: [Frame] = []
    var write: (() -> Void)?
    func note(_ event: String) {
        lock.lock()
        defer { lock.unlock() }
        if pending.last != event { pending.append(event) }
    }
    func render(_ date: Date, _ value: Double) {
        lock.lock()
        defer { lock.unlock() }
        pending.append("render")
        stored.append(Frame(date: date, value: value, events: pending.joined(separator: " ")))
        pending = []
    }
    var frames: [Frame] {
        lock.lock()
        defer { lock.unlock() }
        return stored
    }
}

private struct Moving: View, Animatable {
    let journal: Journal
    let date: Date
    var progress: Double
    nonisolated var animatableData: Double {
        get { progress }
        set {
            progress = newValue
            journal.note("data")
        }
    }
    var body: some View {
        journal.note("body")
        let journal = journal
        let date = date
        let value = progress
        return Canvas { context, size in
            journal.render(date, value)
            context.fill(Path(CGRect(x: 0, y: 0, width: 10 + 80 * value, height: 20)), with: .color(.red))
        }
        .frame(width: 100, height: 20)
    }
}

private struct Root: View {
    let journal: Journal
    @State private var changed = false
    var body: some View {
        journal.write = { withAnimation(.linear(duration: 1)) { changed = true } }
        let target = changed ? 1.0 : 0.0
        let journal = journal
        return TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
            let _ = journal.note("content")
            Moving(journal: journal, date: context.date, progress: target)
        }
    }
}

/// The value that occurs most often, the smallest of them on a tie.
private func common(_ values: [String]) -> String {
    let counts = Dictionary(values.map { ($0, 1) }, uniquingKeysWith: +)
    return counts.sorted { ($1.value, $0.key) < ($0.value, $1.key) }.first?.key ?? "none"
}

@MainActor
func probe_SwiftUI_TimelineView_animation_step_with_schedule_date(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal))
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    defer {
        window.isHidden = true
        window.rootViewController = nil
        ProbeRunLoop.turn(3)
    }
    ProbeRunLoop.run(for: 0.1)
    journal.write?()
    ProbeRunLoop.run(for: 0.6)
    let frames = journal.frames
    // The runs while the value is on its way, without the first and the last two of them.
    let moving = frames.indices.filter { $0 > 0 && frames[$0].value > 0 && frames[$0].value < 1 }
    let inner = Array(moving.dropFirst(2).dropLast(2))
    let newDate = inner.filter { frames[$0].date != frames[$0 - 1].date }
    let newValue = inner.filter { frames[$0].value != frames[$0 - 1].value }
    let both = newDate.filter { frames[$0].value != frames[$0 - 1].value }
    let valueOnly = newValue.filter { frames[$0].date == frames[$0 - 1].date }
    let steps = inner.map { frames[$0].date.timeIntervalSince(frames[$0 - 1].date) * 30 }
    r.record("runs on the way", inner.count >= 8)
    r.record("new date and new value in one run", both.count >= 5)
    r.record("new date without a new value", newDate.count > both.count)
    r.record("new value under the old date", !valueOnly.isEmpty)
    r.record("run with nothing new", inner.contains { !newDate.contains($0) && !newValue.contains($0) })
    r.record("dates step by whole intervals", steps.allSatisfy { abs($0 - $0.rounded()) < 0.001 })
    r.record("value never falls", zip(frames, frames.dropFirst()).allSatisfy { $0.value <= $1.value })
    r.record("events with a new date and value", common(both.map { frames[$0].events }))
    r.record("events with a new value only", common(valueOnly.map { frames[$0].events }))
}
