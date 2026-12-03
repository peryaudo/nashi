// SPDX-License-Identifier: Apache-2.0
// C3: a thread waiting in wait(until:) 0.7 seconds ahead is woken by signal() before the limit:
// its wait returns true and it sees the predicate the probe set under the lock.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var predicate = 0
    var counted = false
    var done = false
    var result = false
    var saw = 0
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

func probe_Foundation_Threading_c3_signal_before_limit_other(_ r: Recorder) {
    let condition = NSCondition()
    let box = Box()
    let worker = Thread {
        condition.lock()
        box.change { box.counted = true }
        let got = condition.wait(until: Date(timeIntervalSinceNow: 0.7))
        let saw = box.predicate
        condition.unlock()
        box.change { box.result = got; box.saw = saw; box.done = true }
    }
    worker.start()
    let counted = box.waitFor { box.counted }
    condition.lock()
    box.predicate = 3
    condition.signal()
    condition.unlock()
    let done = box.waitFor(0.8) { box.done }
    r.record("worker_waiting", counted)
    r.record("worker_done", done)
    r.record("result", box.read { box.result })
    r.record("predicate_seen", box.read { box.saw })
}
