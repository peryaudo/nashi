// SPDX-License-Identifier: Apache-2.0
// T35: Thread.exit() inside the overridden main() of a subclass of Thread: nothing after it runs,
// and the thread ends finished, not executing, not cancelled.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var first = false
    var second = false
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

private final class ProbeThread: Thread {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    override func main() {
        box.change { box.first = true }
        Thread.exit()
        box.change { box.second = true }
    }
}

func probe_Foundation_Threading_t35_exit_subclass_main(_ r: Recorder) {
    let box = Box()
    let t = ProbeThread(box: box)
    t.start()
    let finished = box.waitFor { t.isFinished }
    r.record("ran_before_exit", box.read { box.first })
    r.record("ran_after_exit", box.read { box.second })
    r.record("finished_executing_cancelled", [finished, t.isExecuting, t.isCancelled])
}
