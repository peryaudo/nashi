// SPDX-License-Identifier: Apache-2.0
// O16: the completionBlock of an operation started by hand runs once, sees the operation finished,
// and the property is nil after it ran.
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

func probe_Foundation_Threading_o16_completion_by_hand_other(_ r: Recorder) {
    let box = Box()
    let op = Operation()
    op.completionBlock = {
        let finished = op.isFinished
        box.change { box.completions += 1; box.sawFinished = finished }
    }
    op.start()
    _ = box.waitFor { box.completions >= 1 }
    _ = box.waitFor(0.05) { box.completions > 1 }
    r.record("completions", box.read { box.completions })
    r.record("saw_finished", box.read { box.sawFinished })
    r.record("property_nil_after", op.completionBlock == nil)
}
