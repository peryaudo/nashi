// SPDX-License-Identifier: Apache-2.0
// Q6: a suspended queue of one at a time holds a veryHigh operation that depends on a low one
// added after it; resumed, the low one runs first.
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

func probe_Foundation_Threading_q6_readiness_first(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    queue.isSuspended = true
    let high = BlockOperation { box.change { box.log.append("veryHigh") } }
    high.queuePriority = .veryHigh
    let low = BlockOperation { box.change { box.log.append("low") } }
    low.queuePriority = .low
    high.addDependency(low)
    queue.addOperation(high)
    queue.addOperation(low)
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("log", box.read { box.log })
}
