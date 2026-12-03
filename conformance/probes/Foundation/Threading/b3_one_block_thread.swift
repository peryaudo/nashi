// SPDX-License-Identifier: Apache-2.0
// B3: start() by hand of a BlockOperation of one block: whether the block had run when start()
// returned, and whether it ran on the probe's thread.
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

func probe_Foundation_Threading_b3_one_block_thread(_ r: Recorder) {
    let box = Box()
    box.change { box.probeThread = Thread.current }
    let op = BlockOperation {
        let current = Thread.current
        box.change {
            box.counts[0] += 1
            box.onProbe.append(current === box.probeThread)
        }
    }
    op.start()
    r.record("runs_at_return", box.read { box.counts[0] })
    r.record("on_probe_thread", box.read { box.onProbe })
}
