// SPDX-License-Identifier: Apache-2.0
// C4: wait() in a predicate loop is released by signal(): the worker returns once the probe set
// the predicate (in 2 step(s), each under the lock with a signal()), and its wait() returned at
// least once.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var predicate = 0
    var counted = false
    var done = false
    var returns = 0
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

func probe_Foundation_Threading_c4_wait_signal_loop_other(_ r: Recorder) {
    let condition = NSCondition()
    let box = Box()
    let worker = Thread {
        condition.lock()
        box.change { box.counted = true }
        var returns = 0
        while box.predicate < 2 {
            condition.wait()
            returns += 1
        }
        condition.unlock()
        box.change { box.returns = returns; box.done = true }
    }
    worker.start()
    let counted = box.waitFor { box.counted }
    condition.lock()
    box.predicate = 1
    condition.signal()
    condition.unlock()
    condition.lock()
    box.predicate = 2
    condition.signal()
    condition.unlock()
    let done = box.waitFor { box.done }
    r.record("worker_waiting", counted)
    r.record("worker_returned", done)
    r.record("wait_returned_at_least_once", box.read { box.returns } >= 1)
}
