// SPDX-License-Identifier: Apache-2.0
// O12 with other inputs: addDependency(_:) of two operations that have already finished, one a
// subclass instance, leaves the receiver ready.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var runs = 0
    var completions = 0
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

private final class CountOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        box.change { box.runs += 1 }
    }
}

func probe_Foundation_Threading_o12_add_finished_dependency_other(_ r: Recorder) {
    let box = Box()
    let a = Operation()
    let c = CountOp(box: box)
    a.start()
    c.start()
    let b = Operation()
    b.addDependency(a)
    b.addDependency(c)
    r.record("dependency_finished", a.isFinished && c.isFinished)
    r.record("ready", b.isReady)
    r.record("count", b.dependencies.count)
}
