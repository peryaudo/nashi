// SPDX-License-Identifier: Apache-2.0
// A5: the values of a4_priority_mapping_gap through the instance property: for each, a
// Thread(block:) of its own with threadPriority set before start(), whose block reads
// Thread.threadPriority(); under one limit, whether each block reported and the value it read
// (nil where it did not report), in the order of the inputs.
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

func probe_Foundation_Threading_a5_priority_instance_gap(_ r: Recorder) {
    let values: [Double] = [3.5 / 62, 0.06, 4.0 / 62, 0.07, 4.5 / 62, 5.0 / 62, 0.08, 5.5 / 62, 0.09, 6.0 / 62]
    let box = Box(count: values.count)
    var threads: [Thread] = []
    for (index, value) in values.enumerated() {
        let t = Thread {
            let read = Thread.threadPriority()
            box.change { box.returned[index] = true; box.reads[index] = read }
        }
        t.threadPriority = value
        threads.append(t)
    }
    let end = Date(timeIntervalSinceNow: 0.6)
    for t in threads { t.start() }
    _ = box.waitFor(end) { !box.returned.contains(false) }
    r.record("inputs", values)
    r.record("reported", box.read { box.returned })
    r.record("read", box.read { box.reads })
}
