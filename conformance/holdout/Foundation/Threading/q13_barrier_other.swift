// SPDX-License-Identifier: Apache-2.0
// Q13: a barrier block added to a suspended queue after 2 operations and before 3: the queue's
// operationCount once it is added; resumed, the barrier sees every earlier operation finished and
// no later one started, and each later one sees the barrier done.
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

func probe_Foundation_Threading_q13_barrier_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    for _ in 0..<2 {
        queue.addOperation { box.change { box.earlierDone += 1 } }
    }
    queue.addBarrierBlock {
        box.change {
            box.barrier = [box.earlierDone, box.laterStarted]
            box.flag = true
        }
    }
    r.record("operationCount_after_barrier", queue.operationCount)
    for _ in 0..<3 {
        queue.addOperation {
            box.change {
                box.laterStarted += 1
                box.laterSawBarrier.append(box.flag)
            }
        }
    }
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    r.record("barrier_saw_earlier_done_later_started", box.read { box.barrier })
    r.record("later_saw_barrier", box.read { box.laterSawBarrier.sorted { !$0 && $1 } })
}
