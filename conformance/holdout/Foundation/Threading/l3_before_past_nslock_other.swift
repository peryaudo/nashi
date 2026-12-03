// SPDX-License-Identifier: Apache-2.0
// L3 with other inputs: lock(before:) with a limit one second in the past on a free NSLock:
// whether it takes the lock or gives up, and whether a try() from another thread then fails.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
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

func probe_Foundation_Threading_l3_before_past_nslock_other(_ r: Recorder) {
    let lock = NSLock()
    let box = Box()
    let taken = lock.lock(before: Date(timeIntervalSinceNow: -1))
    let worker = Thread {
        let got = lock.try()
        if got { lock.unlock() }
        box.change { box.result = got; box.done = true }
    }
    worker.start()
    let done = box.waitFor { box.done }
    if taken { lock.unlock() }
    r.record("taken", taken)
    r.record("worker_done", done)
    r.record("worker_try", box.read { box.result })
}
