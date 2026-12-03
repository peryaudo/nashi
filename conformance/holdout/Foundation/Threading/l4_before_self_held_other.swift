// SPDX-License-Identifier: Apache-2.0
// L4 with other inputs: lock(before:) of an NSLock on the thread that holds it, with a limit one
// second in the past and with a limit 0.03 seconds ahead, and whether the lock is still held
// afterwards.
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

func probe_Foundation_Threading_l4_before_self_held_other(_ r: Recorder) {
    let lock = NSLock()
    let box = Box()
    lock.lock()
    let past = lock.lock(before: Date(timeIntervalSinceNow: -1))
    let soon = lock.lock(before: Date(timeIntervalSinceNow: 0.03))
    let worker = Thread {
        let got = lock.try()
        if got { lock.unlock() }
        box.change { box.result = got; box.done = true }
    }
    worker.start()
    let done = box.waitFor { box.done }
    lock.unlock()
    r.record("past", past)
    r.record("soon", soon)
    r.record("worker_done", done)
    r.record("worker_try", box.read { box.result })
}
