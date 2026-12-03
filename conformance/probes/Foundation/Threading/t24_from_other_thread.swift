// SPDX-License-Identifier: Apache-2.0
// T24: from a thread of the probe's own, Thread.main.isMainThread is true, Thread.main is not
// Thread.current, and Thread.isMainThread is false.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var checks: [Bool] = []
    var done = false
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

func probe_Foundation_Threading_t24_from_other_thread(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let checks = [Thread.main.isMainThread, Thread.main !== Thread.current, Thread.isMainThread]
        box.change { box.checks = checks; box.done = true }
    }
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    r.record("done", done)
    r.record("main_is_main_main_not_current_class_is_main", box.read { box.checks })
}
