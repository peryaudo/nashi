// SPDX-License-Identifier: Apache-2.0
// Q23: OperationQueue.current on a thread of the probe started with Thread(block:) is nil.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var checks: [[Bool]] = []
    var log: [String] = []
    var completions = 0
    var counts: [Int] = [0, 0, 0, 0, 0, 0, 0]
    var flag = false
    var live = true
    var running = 0
    var saw: [Int] = []
    var earlierDone = 0
    var laterStarted = 0
    var barrier: [Int] = []
    var laterSawBarrier: [Bool] = []
    var names: [String] = []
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

func probe_Foundation_Threading_q23_current_on_thread(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let isNil = OperationQueue.current == nil
        box.change { box.checks.append([isNil]); box.runs += 1 }
    }
    t.start()
    let done = box.waitFor { box.runs >= 1 }
    r.record("done", done)
    r.record("current_is_nil", box.read { box.checks })
}
