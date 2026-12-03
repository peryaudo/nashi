// SPDX-License-Identifier: Apache-2.0
// O14: cancel() of an operation with 2 unfinished dependencies: isReady, whether dependencies
// still lists them; start() then does not run main() and leaves it finished.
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

func probe_Foundation_Threading_o14_cancel_with_dependency_other(_ r: Recorder) {
    let box = Box()
    let deps = (0..<2).map { _ in Operation() }
    let b = CountOp(box: box)
    for d in deps { b.addDependency(d) }
    b.cancel()
    r.record("ready_after_cancel", b.isReady)
    r.record("dependencies_count", b.dependencies.count)
    b.start()
    r.record("runs", box.read { box.runs })
    r.record("finished", b.isFinished)
}
