// SPDX-License-Identifier: Apache-2.0
// M7 (main): whether a block on the main queue runs while the main run loop runs in a mode of the
// probe's own; then it runs in the default mode.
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

func probe_Foundation_Threading_m7_main_modes(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }

    let box = Box()
    let mode = RunLoop.Mode("probe.Threading.m7_main_modes")
    let keeper = Timer(fire: Date.distantFuture, interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keeper, forMode: mode)
    OperationQueue.main.addOperation {
        guard box.read({ box.live }) else { return }
        box.change { box.runs += 1 }
    }
    for _ in 0..<5 {
        _ = RunLoop.current.run(mode: mode, before: Date(timeIntervalSinceNow: 0.02))
    }
    let ranInMode = box.read { box.runs } > 0
    let ran = ProbeRunLoop.run(until: { box.read { box.runs } > 0 }, timeout: 0.5)
    box.change { box.live = false }
    keeper.invalidate()
    r.record("ran_in_own_mode", ranInMode)
    r.record("ran_in_default_mode", ran)
}
