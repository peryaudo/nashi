// SPDX-License-Identifier: Apache-2.0
// Q8: a suspended queue holds 4 added blocks without running them; resumed, it runs all of them
// and is empty.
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

func probe_Foundation_Threading_q8_suspension_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    for _ in 0..<4 {
        queue.addOperation { box.change { box.runs += 1 } }
    }
    r.record("suspended", queue.isSuspended)
    r.record("operationCount_while_suspended", queue.operationCount)
    r.record("runs_while_suspended", box.read { box.runs })
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("runs_after", box.read { box.runs })
    r.record("operationCount_after", queue.operationCount)
}
