// SPDX-License-Identifier: Apache-2.0
// S1: Thread.setThreadPriority(_:) with 5.5/62, the half between steps 5 and 6,
// called from the only thread of the probe's own; no other thread, queue or timer of the probe's
// exists while it runs.
// Each step is published as soon as it is known: that the body began, the result of the call,
// Thread.threadPriority() after it, and whether the thread finished; all waits share one limit.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var entered = false
    var returned = false
    var result = false
    var readBack = false
    var priority = -1.0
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
    func waitFor(_ end: Date, _ predicate: () -> Bool) -> Bool {
        gate.lock()
        defer { gate.unlock() }
        while !predicate() {
            let now = Date()
            if now >= end { break }
            _ = gate.wait(until: min(end, now.addingTimeInterval(0.02)))
        }
        return predicate()
    }
}

func probe_Foundation_Threading_s1_set_priority_half_5_5(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        box.change { box.entered = true }
        let ok = Thread.setThreadPriority(5.5 / 62.0)
        box.change { box.result = ok; box.returned = true }
        let after = Thread.threadPriority()
        box.change { box.priority = after; box.readBack = true }
    }
    let end = Date(timeIntervalSinceNow: 0.6)
    t.start()
    _ = box.waitFor(end) { box.readBack }
    let finished = box.waitFor(end) { t.isFinished }
    r.record("entered", box.read { box.entered })
    r.record("returned", box.read { box.returned })
    r.record("result", box.read { box.result })
    r.record("read_back", box.read { box.readBack })
    r.record("priority", box.read { box.priority })
    r.record("finished", finished)
}
