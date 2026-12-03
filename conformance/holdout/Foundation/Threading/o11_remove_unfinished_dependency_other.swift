// SPDX-License-Identifier: Apache-2.0
// O11 with other inputs: removeDependency(_:) of both of two unfinished dependencies makes the
// operation ready again, and start() then runs main().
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

func probe_Foundation_Threading_o11_remove_unfinished_dependency_other(_ r: Recorder) {
    let box = Box()
    let a = Operation()
    let c = Operation()
    let b = CountOp(box: box)
    b.addDependency(a)
    b.addDependency(c)
    let before = b.isReady
    b.removeDependency(a)
    let middle = b.isReady
    b.removeDependency(c)
    let after = b.isReady
    b.start()
    r.record("ready_before_middle_after", [before, middle, after])
    r.record("runs", box.read { box.runs })
}
