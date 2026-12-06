// SPDX-License-Identifier: Apache-2.0
// B11 (may end the process): an element of executionBlocks of a BlockOperation of two blocks
// that was started by hand and has finished, read and then called.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var counts = [0, 0]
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

func probe_Foundation_Threading_b11_execution_block_finished(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    op.start()
    r.record("finished", op.isFinished)
    r.record("count", op.executionBlocks.count)
    let block = op.executionBlocks[0]
    r.record("read", true)
    block()
    r.record("called", true)
    r.record("first_block_runs", box.read { box.counts[0] })
}
