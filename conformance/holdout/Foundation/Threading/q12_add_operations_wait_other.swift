// SPDX-License-Identifier: Apache-2.0
// Q12: addOperations(_:waitUntilFinished: true) with 5 operations that take a lock the probe does
// not hold returns once all have finished.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var checks: [[Bool]] = []
    var log: [String] = []
    var completions = 0
    var counts: [Int] = [0, 0, 0, 0, 0, 0, 0]
    var flag = false
    var live = true
    var running = 0
    var saw: [Int] = []
    var earlierDone = 0
    var laterStarted = 0
    var barrier: [Int] = []
    var laterSawBarrier: [Bool] = []
    var names: [String] = []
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

func probe_Foundation_Threading_q12_add_operations_wait_other(_ r: Recorder) {
    let box = Box()
    let lock = NSLock()
    let queue = OperationQueue()
    let ops = (0..<5).map { _ in
        BlockOperation {
            lock.lock()
            lock.unlock()
            box.change { box.runs += 1 }
        }
    }
    queue.addOperations(ops, waitUntilFinished: true)
    r.record("finished", ops.map { $0.isFinished })
    r.record("runs", box.read { box.runs })
}
