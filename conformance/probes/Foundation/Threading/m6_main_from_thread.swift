// SPDX-License-Identifier: Apache-2.0
// M6: a block added to the main queue from a thread of the probe's own runs on the main thread
// once the probe drives the run loop.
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

func probe_Foundation_Threading_m6_main_from_thread(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        OperationQueue.main.addOperation {
            guard box.read({ box.live }) else { return }
            let main = Thread.isMainThread
            box.change { box.checks.append([main]); box.runs += 1 }
        }
        box.change { box.flag = true }
    }
    t.start()
    let added = box.waitFor { box.flag }
    let ran = ProbeRunLoop.run(until: { box.read { box.runs } > 0 }, timeout: 0.5)
    box.change { box.live = false }
    _ = box.waitFor { t.isFinished }
    r.record("added", added)
    r.record("ran", ran)
    r.record("on_main_thread", box.read { box.checks })
}
