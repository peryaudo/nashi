// SPDX-License-Identifier: Apache-2.0
// O9: inside main() of an operation started by hand, one step short of calling start() on it
// again, which ends the process while it executes (memo, "Ended the process"): isExecuting and
// isFinished read inside, and the run count once start() returned.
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

private final class ReentrantOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let executing = isExecuting
        let finished = isFinished
        box.change {
            box.runs += 1
            box.inside = [executing, finished]
        }
    }
}

func probe_Foundation_Threading_o9_start_reentrant(_ r: Recorder) {
    let box = Box()
    let op = ReentrantOp(box: box)
    r.record("runs_before", box.read { box.runs })
    op.start()
    r.record("runs", box.read { box.runs })
    r.record("inside_executing_finished", box.read { box.inside })
}
