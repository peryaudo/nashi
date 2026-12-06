// SPDX-License-Identifier: Apache-2.0
// Q28: cancelAllOperations() called twice on an empty queue returns, leaves operationCount 0, and
// two blocks added afterwards still run.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var runs = 0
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

func probe_Foundation_Threading_q28_cancel_all_empty_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.cancelAllOperations()
    queue.cancelAllOperations()
    r.record("returned", true)
    r.record("operationCount", queue.operationCount)
    for _ in 0..<2 {
        queue.addOperation { box.change { box.runs += 1 } }
    }
    queue.waitUntilAllOperationsAreFinished()
    r.record("runs", box.read { box.runs })
}
