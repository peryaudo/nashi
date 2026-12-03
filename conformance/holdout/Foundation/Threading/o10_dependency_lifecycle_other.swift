// SPDX-License-Identifier: Apache-2.0
// O10: after b.addDependency(a), b lists a and is not ready; once a has run b is ready and still
// lists a; after b.removeDependency(a) the list is empty and b is ready.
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

private final class CountOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let current = Thread.current
        let executing = isExecuting
        let finished = isFinished
        box.change {
            box.runs += 1
            box.inside = [current === box.probeThread, executing, finished]
        }
    }
}

func probe_Foundation_Threading_o10_dependency_lifecycle_other(_ r: Recorder) {
    let box = Box()
    let a = CountOp(box: box)
    let b = CountOp(box: box)
    b.addDependency(a)
    r.record("added_count_same_ready", [b.dependencies.count == 1, b.dependencies.first === a, b.isReady])
    a.start()
    r.record("after_run_ready_count_same", [b.isReady, b.dependencies.count == 1, b.dependencies.first === a])
    b.removeDependency(a)
    r.record("removed_empty_ready", [b.dependencies.isEmpty, b.isReady])
    _ = box
}
