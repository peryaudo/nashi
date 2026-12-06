// SPDX-License-Identifier: Apache-2.0
// S2: threadPriority of a Thread(block:) set before start() to
// 3.5/62, the half between steps 3 and 4 (step 4 if halves
// round away from zero); the block only reads Thread.threadPriority().
// It is the only thread of the probe's own; no other thread, queue or timer of the probe's exists
// while it runs. Whether the block begins within the limit at step 4 is decided by the host's
// scheduling (spec memo S, RULEBOOK R67), so it is not recorded. Recorded: whether a block that
// began read a value other than step 4 (4/62); a block that has not begun at the limit records
// false, as one that read step 4.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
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

func probe_Foundation_Threading_s2_instance_priority_half_3_5(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let read = Thread.threadPriority()
        let otherwise = (read * 62.0).rounded() != 4.0
        box.change { box.otherwise = otherwise; box.done = true }
    }
    t.threadPriority = 3.5 / 62.0
    let end = Date(timeIntervalSinceNow: 0.6)
    t.start()
    _ = box.waitFor(end) { box.done }
    r.record("began_otherwise", box.read { box.otherwise })
}
