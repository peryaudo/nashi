// SPDX-License-Identifier: Apache-2.0
// Q2: 3 block(s) added with addOperation(_:) run once each, on a thread that is neither the main
// thread nor the probe's, with OperationQueue.current the queue; afterwards the queue is empty.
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

func probe_Foundation_Threading_q2_block_runs_other(_ r: Recorder) {
    let box = Box()
    box.change { box.probeThread = Thread.current }
    let queue = OperationQueue()
    for _ in 0..<3 {
        queue.addOperation {
            let current = Thread.current
            let main = Thread.isMainThread
            let isQueue = OperationQueue.current === queue
            box.change {
                box.runs += 1
                box.checks.append([!main, current !== box.probeThread, isQueue])
            }
        }
    }
    queue.waitUntilAllOperationsAreFinished()
    r.record("runs", box.read { box.runs })
    r.record("not_main_not_probe_current_is_queue", box.read { box.checks })
    r.record("operationCount_after", queue.operationCount)
    r.record("operations_empty_after", queue.operations.isEmpty)
}
