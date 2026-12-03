// SPDX-License-Identifier: Apache-2.0
// Q17: a queue with maxConcurrentOperationCount 3 and 3 operations that each wait until 3 are
// running: whether they ran at once.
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

func probe_Foundation_Threading_q17_concurrency_two_other(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 3
    for _ in 0..<3 {
        queue.addOperation {
            box.change { box.running += 1 }
            _ = box.waitFor { box.running >= 3 }
            box.change { box.saw.append(box.running) }
        }
    }
    queue.waitUntilAllOperationsAreFinished()
    r.record("running_seen", box.read { box.saw.sorted() })
}
