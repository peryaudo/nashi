// SPDX-License-Identifier: Apache-2.0
// Q25: a barrier block added to an empty queue of the probe's own: whether it has run when
// waitUntilAllOperationsAreFinished() returns; then, after a bounded wait, that it ran, off the
// main thread, and whether OperationQueue.current inside it is the queue.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var ran = false
    var checks: [Bool] = []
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

func probe_Foundation_Threading_q25_barrier_empty(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.addBarrierBlock {
        let checks = [Thread.isMainThread, OperationQueue.current === queue]
        box.change { box.checks = checks; box.ran = true }
    }
    queue.waitUntilAllOperationsAreFinished()
    r.record("ran_at_wait_return", box.read { box.ran })
    r.record("ran", box.waitFor { box.ran })
    r.record("main_thread_current_is_queue", box.read { box.checks })
}
