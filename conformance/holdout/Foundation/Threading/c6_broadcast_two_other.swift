// SPDX-License-Identifier: Apache-2.0
// C6: broadcast() wakes every one of 3 threads that wait on one predicate the probe sets before
// broadcasting.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var waiting = 0
    var finished = 0
    var flag = false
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

func probe_Foundation_Threading_c6_broadcast_two_other(_ r: Recorder) {
    let condition = NSCondition()
    let box = Box()
    for _ in 0..<3 {
        let worker = Thread {
            condition.lock()
            box.change { box.waiting += 1 }
            while !box.flag { condition.wait() }
            condition.unlock()
            box.change { box.finished += 1 }
        }
        worker.start()
    }
    let all = box.waitFor { box.waiting == 3 }
    condition.lock()
    box.flag = true
    condition.broadcast()
    condition.unlock()
    _ = box.waitFor { box.finished == 3 }
    r.record("all_waiting", all)
    r.record("finished", box.read { box.finished })
}
