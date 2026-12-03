// SPDX-License-Identifier: Apache-2.0
// B5: executionBlocks.count of a BlockOperation of three blocks after it finished: kept or
// released.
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

func probe_Foundation_Threading_b5_blocks_after_finish(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    op.addExecutionBlock { box.change { box.counts[2] += 1 } }
    op.start()
    r.record("finished", op.isFinished)
    r.record("count_after", op.executionBlocks.count)
}
