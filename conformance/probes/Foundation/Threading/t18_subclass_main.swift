// SPDX-License-Identifier: Apache-2.0
// T18: start() of a subclass of Thread that overrides main() runs the override once on a new
// thread; inside, Thread.current is the object and an instance of the subclass.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var runs = 0
    var checks: [Bool] = []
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
        let current = Thread.current
        box.change {
            box.runs += 1
            box.checks = [current === self, current is ProbeThread, current !== box.probeThread]
        }
    }
}

func probe_Foundation_Threading_t18_subclass_main(_ r: Recorder) {
    let box = Box()
    box.change { box.probeThread = Thread.current }
    let t = ProbeThread(box: box)
    t.start()
    _ = box.waitFor { box.runs >= 1 }
    let finished = box.waitFor { t.isFinished }
    _ = box.waitFor(0.05) { box.runs > 1 }
    r.record("runs", box.read { box.runs })
    r.record("is_object_is_subclass_not_probe", box.read { box.checks })
    r.record("finished", finished)
}
