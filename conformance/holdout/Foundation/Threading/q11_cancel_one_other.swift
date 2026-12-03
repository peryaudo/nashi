// SPDX-License-Identifier: Apache-2.0
// Q11: cancel() of operation(s) [0, 3] of 4 in a suspended queue: after resuming and waiting, the
// others ran and the cancelled did not.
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

func probe_Foundation_Threading_q11_cancel_one_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    let ops = (0..<4).map { CountOp(box: box, index: $0) }
    for op in ops { queue.addOperation(op) }
    for i in [0, 3] { ops[i].cancel() }
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("runs", box.read { Array(box.counts.prefix(4)) })
}
