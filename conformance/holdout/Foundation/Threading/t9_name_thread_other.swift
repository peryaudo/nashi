// SPDX-License-Identifier: Apache-2.0
// T9: a name set before start() is read inside through Thread.current.name; a name set inside is
// read by the probe after the thread finished.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var seen: String? = nil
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

func probe_Foundation_Threading_t9_name_thread_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let seen = Thread.current.name
        Thread.current.name = "probe.Threading.t9.other.inside"
        box.change { box.seen = seen; box.done = true }
    }
    t.name = "probe.Threading.t9.other"
    t.start()
    let done = box.waitFor { box.done }
    let finished = box.waitFor { t.isFinished }
    r.record("done", [done, finished])
    r.record("seen_inside", box.read { box.seen })
    r.record("after", t.name)
}
