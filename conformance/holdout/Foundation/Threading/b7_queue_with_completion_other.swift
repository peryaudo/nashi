// SPDX-License-Identifier: Apache-2.0
// B7: a BlockOperation of 4 blocks with a completion block in a queue of the probe's own: each
// block runs once, the completion block runs once, after all blocks.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var counts: [Int] = [0, 0, 0, 0, 0]
    var onProbe: [Bool] = []
    var log: [Int] = []
    var completions = 0
    var atCompletion = -1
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

func probe_Foundation_Threading_b7_queue_with_completion_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    let op = BlockOperation { box.change { box.log.append(0) } }
    op.addExecutionBlock { box.change { box.log.append(1) } }
    op.addExecutionBlock { box.change { box.log.append(2) } }
    op.addExecutionBlock { box.change { box.log.append(3) } }
    op.completionBlock = {
        box.change {
            box.completions += 1
            box.atCompletion = box.log.count
        }
    }
    queue.addOperation(op)
    queue.waitUntilAllOperationsAreFinished()
    _ = box.waitFor { box.completions >= 1 }
    _ = box.waitFor(0.05) { box.completions > 1 }
    r.record("log_sorted", box.read { box.log.sorted() })
    r.record("completions", box.read { box.completions })
    r.record("blocks_run_at_completion", box.read { box.atCompletion })
}
