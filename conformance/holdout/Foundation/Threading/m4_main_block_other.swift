// SPDX-License-Identifier: Apache-2.0
// M4 (main) with other inputs: a block that reads the thread through Thread.current added to
// OperationQueue.main from the main thread: whether it had run when addOperation(_:) returned;
// once the probe drives the run loop it runs on the main thread with OperationQueue.current the
// main queue.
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

func probe_Foundation_Threading_m4_main_block_other(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }
    let box = Box()
    OperationQueue.main.addOperation {
        guard box.read({ box.live }) else { return }
        let current = Thread.current
        let checks = [current.isMainThread, current === Thread.main, OperationQueue.current === OperationQueue.main]
        box.change { box.checks.append(checks); box.runs += 1 }
    }
    let ranAtReturn = box.read { box.runs } > 0
    let ran = ProbeRunLoop.run(until: { box.read { box.runs } > 0 }, timeout: 0.5)
    box.change { box.live = false }
    r.record("ran_at_return", ranAtReturn)
    r.record("ran_after_loop", ran)
    r.record("main_thread_main_object_current_main", box.read { box.checks })
}
