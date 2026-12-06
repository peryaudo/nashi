// SPDX-License-Identifier: Apache-2.0
// A4: one thread of the probe's own calls Thread.setThreadPriority(_:) and then
// Thread.threadPriority() for each of 19 values from 0.0 to 1.0 in order: the results and the
// values read, published step by step under one limit.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = false
    var results: [Bool] = []
    var reads: [Double] = []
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

func probe_Foundation_Threading_a4_priority_mapping(_ r: Recorder) {
    let box = Box()
    let values: [Double] = [0.0, 0.05, 0.1, 0.2, 0.25, 0.26, 0.27, 0.3, 0.4, 0.45, 0.5, 0.55, 0.6, 0.7, 0.75, 0.8, 0.9, 0.95, 1.0]
    let t = Thread {
        for value in values {
            let ok = Thread.setThreadPriority(value)
            let read = Thread.threadPriority()
            box.change { box.results.append(ok); box.reads.append(read) }
        }
        box.change { box.done = true }
    }
    let end = Date(timeIntervalSinceNow: 0.6)
    t.start()
    let done = box.waitFor(end) { box.done }
    _ = box.waitFor(end) { t.isFinished }
    r.record("inputs", values)
    r.record("done", done)
    r.record("results", box.read { box.results })
    r.record("read", box.read { box.reads })
}
