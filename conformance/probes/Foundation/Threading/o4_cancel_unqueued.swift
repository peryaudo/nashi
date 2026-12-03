// SPDX-License-Identifier: Apache-2.0
// O4: cancel() of a new operation in no queue: isCancelled, isFinished read at once, isReady; then
// start() does not run main() and leaves it finished.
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

func probe_Foundation_Threading_o4_cancel_unqueued(_ r: Recorder) {
    let box = Box()
    let op = CountOp(box: box)
    op.cancel()
    r.record("cancelled_finished_ready", [op.isCancelled, op.isFinished, op.isReady])
    op.start()
    r.record("runs", box.read { box.runs })
    r.record("finished_after_start", op.isFinished)
}
