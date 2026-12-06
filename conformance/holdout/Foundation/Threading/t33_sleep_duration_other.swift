// SPDX-License-Identifier: Apache-2.0
// T33: on a thread of the probe's own, Thread.sleep(forTimeInterval: 0.03) lasts at least 0.03
// seconds, and Thread.sleep(until:) a limit 0.03 seconds ahead returns at or after the limit. The
// clock is compared, never recorded.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = false
    var results: [Bool] = []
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

func probe_Foundation_Threading_t33_sleep_duration_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let start = Date()
        Thread.sleep(forTimeInterval: 0.03)
        let lasted = Date().timeIntervalSince(start) >= 0.03
        let limit = Date().addingTimeInterval(0.03)
        Thread.sleep(until: limit)
        let reached = Date() >= limit
        box.change { box.results = [lasted, reached]; box.done = true }
    }
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    r.record("done", done)
    r.record("interval_lasted_limit_reached", box.read { box.results })
}
