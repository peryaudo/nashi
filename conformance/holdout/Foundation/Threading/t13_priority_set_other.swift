// SPDX-License-Identifier: Apache-2.0
// T13: threadPriority set to 0.75 on a new thread before start() reads back, and
// Thread.threadPriority() inside the thread.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var value = -1.0
    var done = false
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

func probe_Foundation_Threading_t13_priority_set_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let inside = Thread.threadPriority()
        box.change { box.value = inside; box.done = true }
    }
    t.threadPriority = 0.75
    let back = t.threadPriority
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    r.record("done", done)
    r.record("read_back", back)
    r.record("inside", box.read { box.value })
}
