// SPDX-License-Identifier: Apache-2.0
// A7: the thread object of a block run by DispatchQueue.global().async, which Thread did not
// start: Thread.isMainThread, whether two reads of Thread.current are one object, its state
// properties, and its name (nil, or the string when it holds no 0x).
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = false
    var checks: [Bool] = []
    var name = ""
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

func probe_Foundation_Threading_a7_dispatch_thread(_ r: Recorder) {
    let box = Box()
    DispatchQueue.global().async {
        let first = Thread.current
        let second = Thread.current
        let checks = [Thread.isMainThread, first === second, first.isExecuting, first.isFinished, first.isCancelled, first.isMainThread]
        let name = first.name
        box.change {
            box.checks = checks
            box.name = name.map { $0.contains("0x") ? "<contains 0x>" : $0 } ?? "<nil>"
            box.done = true
        }
    }
    r.record("done", box.waitFor { box.done })
    r.record("main_same_executing_finished_cancelled_ismain", box.read { box.checks })
    r.record("name", box.read { box.name })
}
