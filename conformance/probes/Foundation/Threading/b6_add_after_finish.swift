// SPDX-License-Identifier: Apache-2.0
// B6: addExecutionBlock(_:) on a BlockOperation that has finished (may end the process):
// isFinished is recorded first.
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

func probe_Foundation_Threading_b6_add_after_finish(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    op.start()
    r.record("finished_before", op.isFinished)
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    r.record("count_after_add", op.executionBlocks.count)
    _ = box.waitFor(0.1) { box.counts[1] > 0 }
    r.record("added_block_runs", box.read { box.counts[1] })
}
