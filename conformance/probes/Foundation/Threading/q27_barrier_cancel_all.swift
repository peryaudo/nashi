// SPDX-License-Identifier: Apache-2.0
// Q27: cancelAllOperations() on a suspended queue that holds two operations and then a barrier
// block: once resumed and waited for, the main() count of each operation and the number of times
// the barrier block ran.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var counts = [0, 0]
    var barrierRuns = 0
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

private final class CountOp: Operation {
    let box: Box
    let index: Int
    init(box: Box, index: Int) {
        self.box = box
        self.index = index
        super.init()
    }
    override func main() {
        let index = self.index
        box.change { box.counts[index] += 1 }
    }
}

func probe_Foundation_Threading_q27_barrier_cancel_all(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    let ops = [CountOp(box: box, index: 0), CountOp(box: box, index: 1)]
    for op in ops { queue.addOperation(op) }
    queue.addBarrierBlock { box.change { box.barrierRuns += 1 } }
    queue.cancelAllOperations()
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    _ = box.waitFor(0.2) { box.barrierRuns > 0 }
    r.record("main_counts", box.read { box.counts })
    r.record("barrier_runs", box.read { box.barrierRuns })
    r.record("cancelled", ops.map { $0.isCancelled })
}
