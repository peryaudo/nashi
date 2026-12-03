// SPDX-License-Identifier: Apache-2.0
// T7: start() on a thread that has finished (may end the process): isFinished is recorded first;
// if the process goes on, whether the block ran a second time.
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

func probe_Foundation_Threading_t7_start_finished(_ r: Recorder) {
    let box = Box()
    let t = Thread { box.change { box.runs += 1 } }
    t.start()
    _ = box.waitFor { box.runs >= 1 }
    let finished = box.waitFor { t.isFinished }
    r.record("finished_before", finished)
    r.record("runs_before", box.read { box.runs })
    t.start()
    _ = box.waitFor(0.1) { box.runs > 1 }
    r.record("runs_after", box.read { box.runs })
}
