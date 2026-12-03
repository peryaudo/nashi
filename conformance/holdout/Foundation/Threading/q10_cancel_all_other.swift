// SPDX-License-Identifier: Apache-2.0
// Q10: cancelAllOperations() on a suspended queue of 2 operations with completion blocks cancels
// each and leaves them in the queue; resumed, none runs main(), each finishes, the queue empties,
// and every completion block runs.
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
        box.change {
            box.runs += 1
            box.counts[index] += 1
            box.log.append(String(index))
        }
    }
}

func probe_Foundation_Threading_q10_cancel_all_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    let ops = (0..<2).map { CountOp(box: box, index: $0) }
    for op in ops {
        op.completionBlock = { box.change { box.completions += 1 } }
        queue.addOperation(op)
    }
    queue.cancelAllOperations()
    r.record("cancelled", ops.map { $0.isCancelled })
    r.record("operationCount_after_cancel", queue.operationCount)
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    _ = box.waitFor { box.completions >= 2 }
    r.record("runs", box.read { Array(box.counts.prefix(2)) })
    r.record("finished", ops.map { $0.isFinished })
    r.record("operationCount_after", queue.operationCount)
    r.record("completions", box.read { box.completions })
}
