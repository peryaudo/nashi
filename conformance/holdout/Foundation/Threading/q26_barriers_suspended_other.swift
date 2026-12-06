// SPDX-License-Identifier: Apache-2.0
// Q26: three barrier blocks added to a suspended empty queue: operationCount, that none runs while
// the queue is suspended, and the order in which they run once it is resumed.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var log: [String] = []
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

func probe_Foundation_Threading_q26_barriers_suspended_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    for index in 0..<3 {
        queue.addBarrierBlock { box.change { box.log.append(String(index)) } }
    }
    r.record("operationCount", queue.operationCount)
    _ = box.waitFor(0.05) { false }
    r.record("ran_while_suspended", box.read { (0..<3).map { box.log.contains(String($0)) } })
    queue.isSuspended = false
    _ = box.waitFor { box.log.count >= 3 }
    queue.waitUntilAllOperationsAreFinished()
    r.record("log", box.read { box.log })
}
