// SPDX-License-Identifier: Apache-2.0
// B6: a BlockOperation of one block started by hand, one step short of addExecutionBlock(_:)
// on it, which ends the process once the operation has finished (memo, "Ended the process"):
// isFinished and the count of executionBlocks at that point.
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
    r.record("count_before_add", op.executionBlocks.count)
    r.record("runs", box.read { box.counts[0] })
}
