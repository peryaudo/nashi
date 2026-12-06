// SPDX-License-Identifier: Apache-2.0
// Q30: an operation of a queue of the probe's own that depends on an operation in no queue and
// not started has not finished; after cancelAllOperations(), whether it finishes, and its main()
// count.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var counts = [0]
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
    let index: Int
    init(box: Box, index: Int) {
        self.box = box
        self.index = index
        super.init()
    }
    override func main() {
        let index = self.index
        box.change { box.counts[index] += 1 }
    }
}

func probe_Foundation_Threading_q30_cancel_frees_dependency(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    let a = Operation()
    let b = CountOp(box: box, index: 0)
    b.addDependency(a)
    queue.addOperation(b)
    r.record("finished_before_cancel", box.waitFor(0.05) { b.isFinished })
    queue.cancelAllOperations()
    r.record("finished_after_cancel", box.waitFor { b.isFinished })
    r.record("main_count", box.read { box.counts[0] })
    a.start()
    queue.waitUntilAllOperationsAreFinished()
}
