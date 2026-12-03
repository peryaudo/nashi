// SPDX-License-Identifier: Apache-2.0
// O3 (main): OperationQueue.current inside main() of an operation started by hand on the main
// thread: nil, the main queue, or another queue.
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

private final class CurrentOp: Operation {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        let current = OperationQueue.current
        let checks = [current == nil, current === OperationQueue.main]
        box.change {
            box.runs += 1
            box.inside = checks
        }
    }
}

func probe_Foundation_Threading_o3_queue_current_inside(_ r: Recorder) {
    let onMain = Thread.isMainThread
    r.record("on_main", onMain)
    guard onMain else { return }
    let box = Box()
    let op = CurrentOp(box: box)
    op.start()
    r.record("ran", box.read { box.runs })
    r.record("current_nil_current_is_main", box.read { box.inside })
}
