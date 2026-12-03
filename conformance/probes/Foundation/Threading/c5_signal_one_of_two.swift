// SPDX-License-Identifier: Apache-2.0
// C5: with two threads inside wait(), one signal() makes one of them return; a second signal()
// makes the other return.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var waiting = 0
    var returned = 0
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

func probe_Foundation_Threading_c5_signal_one_of_two(_ r: Recorder) {
    let condition = NSCondition()
    let box = Box()
    for _ in 0..<2 {
        let worker = Thread {
            condition.lock()
            box.change { box.waiting += 1 }
            condition.wait()
            condition.unlock()
            box.change { box.returned += 1 }
        }
        worker.start()
    }
    let both = box.waitFor { box.waiting == 2 }
    condition.lock()
    condition.signal()
    condition.unlock()
    let one = box.waitFor { box.returned >= 1 }
    _ = box.waitFor(0.05) { box.returned >= 2 }
    let afterOne = box.read { box.returned }
    condition.lock()
    condition.signal()
    condition.unlock()
    let two = box.waitFor { box.returned == 2 }
    r.record("both_waiting", both)
    r.record("one_returned", one)
    r.record("returned_after_one_signal", afterOne)
    r.record("returned_after_two_signals", two ? 2 : box.read { box.returned })
}
