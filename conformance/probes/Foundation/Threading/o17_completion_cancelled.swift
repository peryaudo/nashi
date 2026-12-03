// SPDX-License-Identifier: Apache-2.0
// O17: whether the completionBlock of an operation cancelled before start() runs once it is
// started.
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

func probe_Foundation_Threading_o17_completion_cancelled(_ r: Recorder) {
    let box = Box()
    let op = CountOp(box: box)
    op.completionBlock = { box.change { box.completions += 1 } }
    op.cancel()
    op.start()
    _ = box.waitFor(0.2) { box.completions >= 1 }
    r.record("runs", box.read { box.runs })
    r.record("completions", box.read { box.completions })
}
