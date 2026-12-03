// SPDX-License-Identifier: Apache-2.0
// T5 with other inputs: cancel() twice before start() of a thread whose block counts two steps:
// isCancelled at once; whether start() then runs the block, and isFinished at the end.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var runs = 0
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

func probe_Foundation_Threading_t5_cancel_before_start_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        box.change { box.runs += 1 }
        box.change { box.runs += 1 }
    }
    t.cancel()
    t.cancel()
    let cancelled = t.isCancelled
    t.start()
    let finished = box.waitFor { t.isFinished }
    _ = box.waitFor(0.05) { box.runs > 2 }
    r.record("cancelled_at_once", cancelled)
    r.record("runs", box.read { box.runs / 2 })
    r.record("finished", finished)
    r.record("cancelled_after", t.isCancelled)
}
