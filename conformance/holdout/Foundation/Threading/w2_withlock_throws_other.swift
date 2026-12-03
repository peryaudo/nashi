// SPDX-License-Identifier: Apache-2.0
// W2 with other inputs: a body of withLock(_:) on an NSLock that throws an error of the probe's
// own with another code: the call throws that error, and the lock was given up (try() of another
// thread true).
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

func probe_Foundation_Threading_w2_withlock_throws_other(_ r: Recorder) {
    struct ProbeError: Error { let code: Int }
    let lock = NSLock()
    let box = Box()
    var caught: Int? = nil
    do {
        try lock.withLock { () throws -> Void in throw ProbeError(code: 13) }
    } catch let error as ProbeError {
        caught = error.code
    } catch {
        caught = -1
    }
    let worker = Thread {
        let got = lock.try()
        if got { lock.unlock() }
        box.change { box.result = got; box.done = true }
    }
    worker.start()
    let done = box.waitFor { box.done }
    r.record("caught", caught)
    r.record("worker_done", done)
    r.record("try_after", box.read { box.result })
}
