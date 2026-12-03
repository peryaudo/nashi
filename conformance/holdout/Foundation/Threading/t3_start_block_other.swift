// SPDX-License-Identifier: Apache-2.0
// T3 with other inputs: two Thread(block:) objects started one after the other each run their
// block once on their own thread, which is not the main thread and is executing and not finished
// meanwhile; afterwards both are finished.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var runs = 0
    var inside: [Bool] = []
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

func probe_Foundation_Threading_t3_start_block_other(_ r: Recorder) {
    let first = Box()
    let second = Box()
    func make(_ box: Box) -> Thread {
        let t = Thread {
            let current = Thread.current
            let main = Thread.isMainThread
            box.change {
                box.runs += 1
                box.inside = [current === box.thread, main, box.thread?.isExecuting ?? false, box.thread?.isFinished ?? true]
            }
        }
        box.change { box.thread = t }
        return t
    }
    let a = make(first)
    let b = make(second)
    a.start()
    b.start()
    _ = first.waitFor { first.runs >= 1 }
    _ = second.waitFor { second.runs >= 1 }
    let aFinished = first.waitFor { a.isFinished }
    let bFinished = second.waitFor { b.isFinished }
    r.record("runs", [first.read { first.runs }, second.read { second.runs }])
    r.record("inside_first", first.read { first.inside })
    r.record("inside_second", second.read { second.inside })
    r.record("after_finished_executing", [aFinished, a.isExecuting, bFinished, b.isExecuting])
    r.record("distinct", a !== b)
}
