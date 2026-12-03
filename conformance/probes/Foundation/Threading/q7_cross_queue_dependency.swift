// SPDX-License-Identifier: Apache-2.0
// Q7: an operation of one queue that depends on an operation of a suspended second queue does not
// run until the second queue is resumed and its operation ran.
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

func probe_Foundation_Threading_q7_cross_queue_dependency(_ r: Recorder) {
    let box = Box()
    let first = OperationQueue()
    let second = OperationQueue()
    second.isSuspended = true
    let a = BlockOperation { box.change { box.log.append("a") } }
    let b = BlockOperation { box.change { box.log.append("b") } }
    b.addDependency(a)
    second.addOperation(a)
    first.addOperation(b)
    _ = box.waitFor(0.1) { box.log.contains("b") }
    r.record("b_runs_while_suspended", box.read { box.log.filter { $0 == "b" }.count })
    second.isSuspended = false
    second.waitUntilAllOperationsAreFinished()
    first.waitUntilAllOperationsAreFinished()
    r.record("log", box.read { box.log })
}
