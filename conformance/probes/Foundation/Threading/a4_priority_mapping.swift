// SPDX-License-Identifier: Apache-2.0
// A4: for each of 19 values from 0.0 to 1.0, a thread of its own calls
// Thread.setThreadPriority(_:) and then Thread.threadPriority(); under one limit, whether each call
// returned, the result of each that returned and the value read after it (nil where the call did
// not return), in the order of the inputs.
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

func probe_Foundation_Threading_a4_priority_mapping(_ r: Recorder) {
    let values: [Double] = [0.0, 0.05, 0.1, 0.2, 0.25, 0.26, 0.27, 0.3, 0.4, 0.45, 0.5, 0.55, 0.6, 0.7, 0.75, 0.8, 0.9, 0.95, 1.0]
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
