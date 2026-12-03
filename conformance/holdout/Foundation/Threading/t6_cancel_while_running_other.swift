// SPDX-License-Identifier: Apache-2.0
// T6: cancel() of a running thread from the probe sets the state the thread reads as
// Thread.current.isCancelled, which was false before. Other inputs: the probe calls cancel()
// twice.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var started = false
    var go = false
    var before = true
    var saw = false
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

func probe_Foundation_Threading_t6_cancel_while_running_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let before = Thread.current.isCancelled
        box.change { box.before = before; box.started = true }
        _ = box.waitFor { box.go }
        let saw = Thread.current.isCancelled
        box.change { box.saw = saw; box.done = true }
    }
    t.start()
    let started = box.waitFor { box.started }
    t.cancel()
    t.cancel()
    box.change { box.go = true }
    let done = box.waitFor { box.done }
    let finished = box.waitFor { t.isFinished }
    r.record("started", started)
    r.record("done", done)
    r.record("cancelled_inside_before_and_after", box.read { [box.before, box.saw] })
    r.record("cancelled_property", t.isCancelled)
    r.record("finished", finished)
}
