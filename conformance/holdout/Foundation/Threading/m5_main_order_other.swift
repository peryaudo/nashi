// SPDX-License-Identifier: Apache-2.0
// M5: 4 blocks added to the main queue run in the order they were added once the probe drives the
// run loop.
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

func probe_Foundation_Threading_m5_main_order_other(_ r: Recorder) {
    let box = Box()
    for i in 0..<4 {
        OperationQueue.main.addOperation {
            guard box.read({ box.live }) else { return }
            box.change { box.log.append(String(i)) }
        }
    }
    _ = ProbeRunLoop.run(until: { box.read { box.log.count } >= 4 }, timeout: 0.5)
    box.change { box.live = false }
    r.record("log", box.read { box.log })
}
