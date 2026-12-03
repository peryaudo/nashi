// SPDX-License-Identifier: Apache-2.0
// L6: a thread waiting in lock(before:) 0.6 seconds ahead on a NSLock the probe holds gets the
// lock when the probe unlocks it before the limit.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var waiting = false
    var done = false
    var result = false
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

func probe_Foundation_Threading_l6_waiter_released_other(_ r: Recorder) {
    let lock = NSLock()
    let box = Box()
    lock.lock()
    let worker = Thread {
        box.change { box.waiting = true }
        let got = lock.lock(before: Date(timeIntervalSinceNow: 0.6))
        if got { lock.unlock() }
        box.change { box.result = got; box.done = true }
    }
    worker.start()
    let waiting = box.waitFor { box.waiting }
    lock.unlock()
    let done = box.waitFor(0.8) { box.done }
    r.record("worker_waiting", waiting)
    r.record("worker_done", done)
    r.record("worker_result", box.read { box.result })
}
