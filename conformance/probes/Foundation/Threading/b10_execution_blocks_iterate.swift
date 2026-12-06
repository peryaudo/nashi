// SPDX-License-Identifier: Apache-2.0
// B10 (may end the process): executionBlocks of a BlockOperation of two blocks that was not
// started, iterated with for-in and with map, no element called: the turns, and no block ran.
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

func probe_Foundation_Threading_b10_execution_blocks_iterate(_ r: Recorder) {
    let box = Box()
    let op = BlockOperation { box.change { box.counts[0] += 1 } }
    op.addExecutionBlock { box.change { box.counts[1] += 1 } }
    var turns = 0
    for _ in op.executionBlocks { turns += 1 }
    r.record("for_in_turns", turns)
    r.record("map_count", op.executionBlocks.map { _ in 1 }.count)
    r.record("runs_per_block", box.read { box.counts })
}
