// SPDX-License-Identifier: Apache-2.0
// B8 (may end the process): an element of executionBlocks read apart from its call, on a
// BlockOperation of two blocks that was not started. Each step is recorded as soon as it is done,
// so the last record tells where a run ended.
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

func probe_Foundation_Threading_b8_execution_block_read_then_call(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    r.record("count", op.executionBlocks.count)
    let block = op.executionBlocks[1]
    r.record("read", true)
    r.record("count_after_read", op.executionBlocks.count)
    block()
    r.record("called", true)
    r.record("second_block_runs", box.read { box.counts[1] })
    r.record("first_block_runs", box.read { box.counts[0] })
    r.record("executing_finished", [op.isExecuting, op.isFinished])
}
