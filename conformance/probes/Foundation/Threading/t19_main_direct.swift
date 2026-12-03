// SPDX-License-Identifier: Apache-2.0
// T19: main() called directly on an unstarted Thread(block:): whether the block runs, on which
// thread, and the states afterwards.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var onProbe = false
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

func probe_Foundation_Threading_t19_main_direct(_ r: Recorder) {
    let box = Box()
    box.change { box.probeThread = Thread.current }
    let t = Thread {
        let current = Thread.current
        box.change { box.runs += 1; box.onProbe = current === box.probeThread }
    }
    t.main()
    r.record("runs", box.read { box.runs })
    r.record("on_probe_thread", box.read { box.onProbe })
    r.record("executing_finished", [t.isExecuting, t.isFinished])
}
