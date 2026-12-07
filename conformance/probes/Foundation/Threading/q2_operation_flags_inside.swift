// SPDX-License-Identifier: Apache-2.0
// Q2 with an operation: a subclass of Operation that overrides main(), run by a queue of the
// probe's own on another thread, reads isAsynchronous and isConcurrent false and isExecuting true
// inside main(); after the queue is done the two flags are still false.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var runs = 0
    var inside: [Bool] = []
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

private final class FlagOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let flags = [isAsynchronous, isConcurrent, isExecuting, isFinished]
        box.change {
            box.runs += 1
            box.inside = flags
        }
    }
}

func probe_Foundation_Threading_q2_operation_flags_inside(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    let op = FlagOp(box: box)
    queue.addOperation(op)
    queue.waitUntilAllOperationsAreFinished()
    _ = box.waitFor { box.runs >= 1 }
    r.record("runs", box.read { box.runs })
    r.record("inside_asynchronous_concurrent_executing_finished", box.read { box.inside })
    r.record("after_asynchronous_concurrent", [op.isAsynchronous, op.isConcurrent])
    r.record("after_finished", op.isFinished)
}
