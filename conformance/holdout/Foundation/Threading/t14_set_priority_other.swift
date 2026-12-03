// SPDX-License-Identifier: Apache-2.0
// T14: Thread.setThreadPriority(_:) from a thread of the probe's own with 0.3, 1.5, -0.5: each
// result and Thread.threadPriority() after it.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var results: [Bool] = []
    var priorities: [Double] = []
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

func probe_Foundation_Threading_t14_set_priority_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        var results: [Bool] = []
        var priorities: [Double] = []
        for value in [0.3, 1.5, -0.5] {
            results.append(Thread.setThreadPriority(value))
            priorities.append(Thread.threadPriority())
        }
        box.change { box.results = results; box.priorities = priorities; box.done = true }
    }
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    r.record("done", done)
    r.record("results", box.read { box.results })
    r.record("priorities", box.read { box.priorities })
}
