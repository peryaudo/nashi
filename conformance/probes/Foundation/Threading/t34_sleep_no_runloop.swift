// SPDX-License-Identifier: Apache-2.0
// T34 (main): a block added to OperationQueue.main has not run when Thread.sleep(forTimeInterval:
// 0.05) on the main thread returns (no run loop runs during a sleep); it runs once the probe
// drives the loop.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var live = true
    var ran = false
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

func probe_Foundation_Threading_t34_sleep_no_runloop(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }
    let box = Box()
    OperationQueue.main.addOperation {
        guard box.read({ box.live }) else { return }
        box.change { box.ran = true }
    }
    Thread.sleep(forTimeInterval: 0.05)
    let ranDuringSleep = box.read { box.ran }
    let ran = ProbeRunLoop.run(until: { box.read { box.ran } }, timeout: 0.5)
    box.change { box.live = false }
    r.record("ran_after_sleep", ranDuringSleep)
    r.record("ran_after_loop", ran)
}
