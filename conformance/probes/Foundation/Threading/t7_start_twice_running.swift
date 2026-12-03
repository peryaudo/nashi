// SPDX-License-Identifier: Apache-2.0
// T7: a thread started once whose block still waits, one step short of calling start() on it
// again, which ends the process (memo, "Ended the process"): whether the block had begun, then
// the run count once it was released and the thread finished.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var runs = 0
    var release = false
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

func probe_Foundation_Threading_t7_start_twice_running(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        box.change { box.runs += 1 }
        _ = box.waitFor { box.release }
    }
    t.start()
    r.record("block_began", box.waitFor { box.runs >= 1 })
    box.change { box.release = true }
    r.record("finished", box.waitFor { t.isFinished })
    r.record("runs", box.read { box.runs })
}
