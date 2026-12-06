// SPDX-License-Identifier: Apache-2.0
// A4: the same as a4_priority_mapping for values near the lowest step and at halves of a step of
// 1/62: a thread of its own per value calls Thread.setThreadPriority(_:) and then
// Thread.threadPriority(); whether each call returned, its result and the value read after it
// (nil where the call did not return), in the order of the inputs.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var returned: [Bool]
    var results: [Bool?]
    var reads: [Double?]
    init(count: Int) {
        returned = Array(repeating: false, count: count)
        results = Array(repeating: nil, count: count)
        reads = Array(repeating: nil, count: count)
    }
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

func probe_Foundation_Threading_a4_priority_mapping_fine(_ r: Recorder) {
    let values: [Double] = [0.001, 0.005, 0.008, 0.01, 0.012, 0.015, 1.0 / 62, 0.02, 0.03, 0.05, 0.5 / 62, 1.5 / 62, 2.5 / 62, 15.5 / 62, 30.5 / 62, 31.5 / 62, 60.5 / 62, 61.5 / 62]
    let box = Box(count: values.count)
    var threads: [Thread] = []
    for (index, value) in values.enumerated() {
        let t = Thread {
            let ok = Thread.setThreadPriority(value)
            let read = Thread.threadPriority()
            box.change { box.returned[index] = true; box.results[index] = ok; box.reads[index] = read }
        }
        threads.append(t)
    }
    let end = Date(timeIntervalSinceNow: 0.6)
    for t in threads { t.start() }
    _ = box.waitFor(end) { !box.returned.contains(false) }
    r.record("inputs", values)
    r.record("returned", box.read { box.returned })
    r.record("results", box.read { box.results })
    r.record("read", box.read { box.reads })
}
