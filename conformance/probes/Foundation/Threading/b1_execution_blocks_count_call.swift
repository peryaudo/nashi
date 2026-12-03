// SPDX-License-Identifier: Apache-2.0
// B1: executionBlocks of a BlockOperation counts the blocks given (2 in all), and holding them
// does not start the operation. Reading an element of the array ended the process (memo,
// "Ended the process"), so this probe stops one step short of that read.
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

func probe_Foundation_Threading_b1_execution_blocks_count_call(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    var counts = [op.executionBlocks.count]
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    counts.append(op.executionBlocks.count)
    r.record("counts_after_each_add", counts)
    r.record("runs_per_block", box.read { Array(box.counts.prefix(2)) })
    r.record("executing_finished", [op.isExecuting, op.isFinished])
}
