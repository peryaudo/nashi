// SPDX-License-Identifier: Apache-2.0
// Q12 with other inputs: addOperations(_:waitUntilFinished: false) with two operations on a
// suspended queue returns at once with them queued and not run; resumed, they run.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var log: [String] = []
    var runs = 0
    var main: [Bool] = []
    var flag = false
    var live = true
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

func probe_Foundation_Threading_q12_add_operations_nowait_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    let ops = (0..<2).map { _ in BlockOperation { box.change { box.runs += 1 } } }
    queue.addOperations(ops, waitUntilFinished: false)
    r.record("returned", true)
    r.record("operationCount", queue.operationCount)
    r.record("runs_while_suspended", box.read { box.runs })
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("runs_after", box.read { box.runs })
}
