// SPDX-License-Identifier: Apache-2.0
// T15 with other inputs: two blocks given to detachNewThread(_:) run once each on threads that are
// neither the main thread nor the probe's; afterwards isMultiThreaded() is true.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var checks: [Bool] = []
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

func probe_Foundation_Threading_t15_detach_other(_ r: Recorder) {
    let first = Box()
    let second = Box()
    for box in [first, second] {
        box.change { box.probeThread = Thread.current }
        Thread.detachNewThread {
            let current = Thread.current
            let main = Thread.isMainThread
            box.change {
                box.runs += 1
                box.checks = [!main, current !== box.probeThread]
            }
        }
    }
    _ = first.waitFor { first.runs >= 1 }
    _ = second.waitFor { second.runs >= 1 }
    _ = first.waitFor(0.05) { first.runs > 1 }
    r.record("runs", [first.read { first.runs }, second.read { second.runs }])
    r.record("not_main_not_probe", [first.read { first.checks }, second.read { second.checks }])
    r.record("isMultiThreaded", Thread.isMultiThreaded())
}
