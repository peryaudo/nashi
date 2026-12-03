// SPDX-License-Identifier: Apache-2.0
// C1: wait(until: Date(timeIntervalSinceNow: -2)) with the condition locked and no signal returns
// false, and the probe still holds the lock afterwards: another thread's lock() gets it only once
// the probe unlocks.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var got = false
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

func probe_Foundation_Threading_c1_wait_past_returns_false_other(_ r: Recorder) {
    let condition = NSCondition()
    let box = Box()
    condition.lock()
    let result = condition.wait(until: Date(timeIntervalSinceNow: -2))
    let worker = Thread {
        condition.lock()
        box.change { box.got = true }
        condition.unlock()
    }
    worker.start()
    let whileHeld = box.waitFor(0.05) { box.got }
    condition.unlock()
    let after = box.waitFor { box.got }
    r.record("result", result)
    r.record("worker_got_it_while_held", whileHeld)
    r.record("worker_got_it_after_unlock", after)
}
