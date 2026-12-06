// SPDX-License-Identifier: Apache-2.0
// S4, through the call (the route of S1): Thread.setThreadPriority(_:) with 3.5/62, the half between steps 3 and 4 (step 4 if halves
// round away from zero),
// called from the only thread of the probe's own; no other thread, queue or timer of the probe's
// exists while it runs.
// Recorded: that the body began, whether the call returned within the limit, and whether a call
// that returned gave false or was followed by a Thread.threadPriority() other than step 4 (4/62);
// a call that has not returned at the limit records false for both of the last two.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var entered = false
    var returned = false
    var otherwise = false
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

func probe_Foundation_Threading_s4_set_priority_half_3_5(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        box.change { box.entered = true }
        let ok = Thread.setThreadPriority(3.5 / 62.0)
        box.change { box.returned = true }
        let after = Thread.threadPriority()
        let otherwise = !ok || (after * 62.0).rounded() != 4.0
        box.change { box.otherwise = otherwise; box.done = true }
    }
    let end = Date(timeIntervalSinceNow: 0.6)
    t.start()
    _ = box.waitFor(end) { box.done }
    r.record("entered", box.read { box.entered })
    r.record("returned", box.read { box.returned })
    r.record("returned_otherwise", box.read { box.otherwise })
}
