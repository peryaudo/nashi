// SPDX-License-Identifier: Apache-2.0
// O20: waitUntilFinished() of an operation of one queue whose main() waits for a flag that an
// operation of another queue sets returns once it finished; the flag is then set.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var inside: [Bool] = []
    var completions = 0
    var sawFinished = false
    var flag = false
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

func probe_Foundation_Threading_o20_wait_cross_queue(_ r: Recorder) {
    let box = Box()
    let first = OperationQueue()
    let second = OperationQueue()
    let waiter = BlockOperation {
        let saw = box.waitFor { box.flag }
        box.change { box.sawFinished = saw }
    }
    let setter = BlockOperation { box.change { box.flag = true } }
    first.addOperation(waiter)
    second.addOperation(setter)
    waiter.waitUntilFinished()
    r.record("finished", waiter.isFinished)
    r.record("flag", box.read { box.flag })
    r.record("waiter_saw_flag", box.read { box.sawFinished })
    second.waitUntilAllOperationsAreFinished()
}
