// SPDX-License-Identifier: Apache-2.0
// B1: executionBlocks of a BlockOperation counts the blocks given (3 in all), and holding them
// does not start the operation. The earlier source of this probe called executionBlocks[2]
// by hand; the oracle run of cycle 55 ended the process on that read of an element (the
// Swift array bridged from the operation's blocks could not take the element), as it did for
// the public probe beside it, so the probe now stops one step short of the read.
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

func probe_Foundation_Threading_b1_execution_blocks_count_call_other(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    var counts = [op.executionBlocks.count]
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    counts.append(op.executionBlocks.count)
    op.addExecutionBlock { box.change { box.counts[2] += 1 } }
    counts.append(op.executionBlocks.count)
    r.record("counts_after_each_add", counts)
    r.record("runs_per_block", box.read { Array(box.counts.prefix(3)) })
    r.record("executing_finished", [op.isExecuting, op.isFinished])
}
