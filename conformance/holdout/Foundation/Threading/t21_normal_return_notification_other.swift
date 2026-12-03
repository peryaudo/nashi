// SPDX-License-Identifier: Apache-2.0
// T21 with other inputs: whether NSThreadWillExit is posted for a thread whose block does some
// work and returns normally.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var first = 0
    var deliveries = 0
    func change(_ body: () -> Void) {
        gate.lock()
        body()
        gate.broadcast()
        gate.unlock()
    }
    func read<T>(_ body: () -> T) -> T {
        gate.lock()
        defer { gate.unlock() }
        return body()
    }
    func waitFor(_ seconds: Double = 0.5, _ predicate: () -> Bool) -> Bool {
        gate.lock()
        defer { gate.unlock() }
        let end = Date(timeIntervalSinceNow: seconds)
        while !predicate() {
            let now = Date()
            if now >= end { break }
            _ = gate.wait(until: min(end, now.addingTimeInterval(0.02)))
        }
        return predicate()
    }
}

func probe_Foundation_Threading_t21_normal_return_notification_other(_ r: Recorder) {
    let box = Box()
    let center = NotificationCenter.default
    let t = Thread {
        for _ in 0..<3 { box.change { box.first += 1 } }
    }
    box.change { box.thread = t }
    let token = center.addObserver(forName: .NSThreadWillExit, object: t, queue: nil) { _ in
        box.change { box.deliveries += 1 }
    }
    t.start()
    let finished = box.waitFor { t.isFinished }
    center.removeObserver(token)
    r.record("ran", box.read { box.first })
    r.record("deliveries", box.read { box.deliveries })
    r.record("finished", finished)
}
