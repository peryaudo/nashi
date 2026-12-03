// SPDX-License-Identifier: Apache-2.0
// T18 with other inputs: two objects of a subclass of Thread that overrides main(), started one
// after the other, each run the override once on a thread of their own.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var checks: [Bool] = []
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

private final class ProbeThread: Thread {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let current = Thread.current
        box.change {
            box.runs += 1
            box.checks = [current === self, current is ProbeThread, current !== box.probeThread]
        }
    }
}

func probe_Foundation_Threading_t18_subclass_main_other(_ r: Recorder) {
    let first = Box()
    let second = Box()
    first.change { first.probeThread = Thread.current }
    second.change { second.probeThread = Thread.current }
    let a = ProbeThread(box: first)
    let b = ProbeThread(box: second)
    a.start()
    b.start()
    _ = first.waitFor { first.runs >= 1 }
    _ = second.waitFor { second.runs >= 1 }
    let finished = [first.waitFor { a.isFinished }, second.waitFor { b.isFinished }]
    r.record("runs", [first.read { first.runs }, second.read { second.runs }])
    r.record("is_object_is_subclass_not_probe", [first.read { first.checks }, second.read { second.checks }])
    r.record("finished", finished)
}
