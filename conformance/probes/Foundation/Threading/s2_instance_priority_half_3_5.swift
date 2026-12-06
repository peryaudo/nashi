// SPDX-License-Identifier: Apache-2.0
// S2: threadPriority of a Thread(block:) set before start() to
// 3.5/62, the half between steps 3 and 4; the block only reads Thread.threadPriority().
// It is the only thread of the probe's own; no other thread, queue or timer of the probe's exists
// while it runs. Each step is published as soon as it is known: that the block began, the value
// it read, and whether the thread finished; all waits share one limit.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var entered = false
    var readBack = false
    var priority = -1.0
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
    func waitFor(_ end: Date, _ predicate: () -> Bool) -> Bool {
        gate.lock()
        defer { gate.unlock() }
        while !predicate() {
            let now = Date()
            if now >= end { break }
            _ = gate.wait(until: min(end, now.addingTimeInterval(0.02)))
        }
        return predicate()
    }
}

func probe_Foundation_Threading_s2_instance_priority_half_3_5(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        box.change { box.entered = true }
        let read = Thread.threadPriority()
        box.change { box.priority = read; box.readBack = true }
    }
    t.threadPriority = 3.5 / 62.0
    let end = Date(timeIntervalSinceNow: 0.6)
    t.start()
    _ = box.waitFor(end) { box.readBack }
    let finished = box.waitFor(end) { t.isFinished }
    r.record("entered", box.read { box.entered })
    r.record("read_back", box.read { box.readBack })
    r.record("priority", box.read { box.priority })
    r.record("finished", finished)
}
