// SPDX-License-Identifier: Apache-2.0
// Q5: a suspended queue of one at a time holds operations added with the priorities veryLow, high,
// normal, veryHigh, low; resumed, the order in which they ran: by priority, or as added.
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

func probe_Foundation_Threading_q5_priority_order_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    queue.isSuspended = true
    let priorities: [Operation.QueuePriority] = [.veryLow, .high, .normal, .veryHigh, .low]
    var ops: [CountOp] = []
    for (i, p) in priorities.enumerated() {
        let op = CountOp(box: box, index: i)
        op.queuePriority = p
        ops.append(op)
        queue.addOperation(op)
    }
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("log", box.read { box.log })
}
