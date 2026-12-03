// SPDX-License-Identifier: Apache-2.0
// W3 with other inputs: withLock(_:) on an NSRecursiveLock the thread holds twice runs the body;
// after it returns and two unlock() calls, a try() of another thread is true.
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

func probe_Foundation_Threading_w3_withlock_recursive_held_other(_ r: Recorder) {
    let lock = NSRecursiveLock()
    let box = Box()
    lock.lock()
    lock.lock()
    let ran = lock.withLock { true }
    lock.unlock()
    lock.unlock()
    let worker = Thread {
        let got = lock.try()
        if got { lock.unlock() }
        box.change { box.result = got; box.done = true }
    }
    worker.start()
    let done = box.waitFor { box.done }
    r.record("ran", ran)
    r.record("worker_done", done)
    r.record("worker_try", box.read { box.result })
}
