// SPDX-License-Identifier: Apache-2.0
// W4: withLock(_:) on an NSCondition used as NSLocking: while the body runs another thread's
// lock() has not got the condition; after the body it gets it.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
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

func probe_Foundation_Threading_w4_withlock_condition(_ r: Recorder) {
    let condition = NSCondition()
    let box = Box()
    let locking: any NSLocking = condition
    var duringBody = true
    locking.withLock {
        let worker = Thread {
            condition.lock()
            box.change { box.done = true }
            condition.unlock()
        }
        worker.start()
        duringBody = box.waitFor(0.05) { box.done }
    }
    let after = box.waitFor { box.done }
    r.record("worker_got_it_during_body", duringBody)
    r.record("worker_got_it_after", after)
}
