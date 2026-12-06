// SPDX-License-Identifier: Apache-2.0
// A5: for each of 0.0, 0.1, 0.4, 0.6, 0.9 and 1.0, a Thread(block:) with threadPriority set before
// start(), whose block reads Thread.threadPriority(); the values read, in the order of the inputs
// (-1 where a thread did not report).
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var reads: [Double] = [-1, -1, -1, -1, -1, -1]
    var reported = [false, false, false, false, false, false]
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

func probe_Foundation_Threading_a5_priority_instance_before_start(_ r: Recorder) {
    let box = Box()
    let values: [Double] = [0.0, 0.1, 0.4, 0.6, 0.9, 1.0]
    var threads: [Thread] = []
    for (index, value) in values.enumerated() {
        let t = Thread {
            let read = Thread.threadPriority()
            box.change { box.reads[index] = read; box.reported[index] = true }
        }
        t.threadPriority = value
        threads.append(t)
        t.start()
        _ = box.waitFor(0.1) { box.reported[index] }
    }
    for t in threads { _ = box.waitFor(0.1) { t.isFinished } }
    r.record("inputs", values)
    r.record("reported", box.read { box.reported })
    r.record("read", box.read { box.reads })
}
