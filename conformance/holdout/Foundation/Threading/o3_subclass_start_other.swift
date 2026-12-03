// SPDX-License-Identifier: Apache-2.0
// O3: start() of 2 instance(s) of a subclass that overrides main() runs main() once each on the
// probe's thread before returning; inside, executing and not finished; afterwards, finished and
// not executing.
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

func probe_Foundation_Threading_o3_subclass_start_other(_ r: Recorder) {
    var counts: [Int] = []
    var inside: [[Bool]] = []
    var after: [[Bool]] = []
    var ops: [CountOp] = []
    for _ in 0..<2 {
        let box = Box()
        box.change { box.probeThread = Thread.current }
        let op = CountOp(box: box)
        ops.append(op)
        op.start()
        counts.append(box.read { box.runs })
        inside.append(box.read { box.inside })
        after.append([op.isExecuting, op.isFinished])
    }
    r.record("runs_at_return", counts)
    r.record("inside_on_probe_executing_finished", inside)
    r.record("after_executing_finished", after)
}
