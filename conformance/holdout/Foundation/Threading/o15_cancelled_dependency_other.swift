// SPDX-License-Identifier: Apache-2.0
// O15 with other inputs: a subclass dependency that was cancelled and not started: whether the
// dependent subclass operation is ready; after the dependency was started, it is.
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

func probe_Foundation_Threading_o15_cancelled_dependency_other(_ r: Recorder) {
    let box = Box()
    let a = CountOp(box: box)
    let b = CountOp(box: box)
    b.addDependency(a)
    a.cancel()
    let afterCancel = b.isReady
    a.start()
    r.record("ready_after_cancel", afterCancel)
    r.record("ready_after_start", b.isReady)
}
