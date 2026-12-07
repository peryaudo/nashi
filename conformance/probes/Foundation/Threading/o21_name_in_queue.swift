// SPDX-License-Identifier: Apache-2.0
// O21 with a queue: the name set on an operation is the name of the element listed by a
// suspended queue it was added to, the name main() reads while the queue runs it, and the name
// after it has finished.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var runs = 0
    var nameInside: String?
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

private final class NameOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let seen = name
        box.change {
            box.runs += 1
            box.nameInside = seen
        }
    }
}

func probe_Foundation_Threading_o21_name_in_queue(_ r: Recorder) {
    let box = Box()
    let queue = OperationQueue()
    queue.isSuspended = true
    let op = NameOp(box: box)
    op.name = "probe.queued"
    queue.addOperation(op)
    let listed = queue.operations.first?.name
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    _ = box.waitFor { box.runs >= 1 }
    r.record("listed_name", listed)
    r.record("runs", box.read { box.runs })
    r.record("name_inside", box.read { box.nameInside })
    r.record("name_after", op.name)
}
