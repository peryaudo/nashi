// SPDX-License-Identifier: Apache-2.0
// Q29: cancelAllOperations() while the first of two operations of a queue of one at a time runs:
// both are cancelled at once and the first still executes; the first sees itself cancelled, the
// second's main() never runs, both finish, and both completion blocks run.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var counts = [0]
    var began = false
    var released = false
    var sawCancelled = false
    var completions = 0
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

private final class Blocker: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        box.change { box.began = true }
        _ = box.waitFor { box.released }
        let cancelled = isCancelled
        box.change { box.sawCancelled = cancelled }
    }
}

func probe_Foundation_Threading_q29_cancel_all_running(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let first = Blocker(box: box)
    let second = CountOp(box: box, index: 0)
    first.completionBlock = { box.change { box.completions += 1 } }
    second.completionBlock = { box.change { box.completions += 1 } }
    queue.addOperation(first)
    queue.addOperation(second)
    let began = box.waitFor { box.began }
    queue.cancelAllOperations()
    r.record("began", began)
    r.record("cancelled_at_once", [first.isCancelled, second.isCancelled])
    r.record("first_executing", first.isExecuting)
    box.change { box.released = true }
    queue.waitUntilAllOperationsAreFinished()
    r.record("first_saw_cancelled", box.read { box.sawCancelled })
    r.record("second_main_count", box.read { box.counts[0] })
    r.record("finished", [first.isFinished, second.isFinished])
    _ = box.waitFor { box.completions >= 2 }
    _ = box.waitFor(0.05) { box.completions > 2 }
    r.record("completions", box.read { box.completions })
}
