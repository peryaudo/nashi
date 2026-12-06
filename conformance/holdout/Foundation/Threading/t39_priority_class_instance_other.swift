// SPDX-License-Identifier: Apache-2.0
// T39: on a thread of the probe's own after Thread.setThreadPriority(0.75): Thread.threadPriority()
// and Thread.current.threadPriority, whether they are equal, and threadPriority of the thread
// object after it finished.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var done = false
    var result = false
    var values: [Double] = []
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

func probe_Foundation_Threading_t39_priority_class_instance_other(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let ok = Thread.setThreadPriority(0.75)
        let fromClass = Thread.threadPriority()
        let fromInstance = Thread.current.threadPriority
        box.change {
            box.result = ok
            box.values = [fromClass, fromInstance]
            box.done = true
        }
    }
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    r.record("done", done)
    r.record("result", box.read { box.result })
    r.record("class_method_instance_property", box.read { box.values })
    r.record("equal", box.read { box.values.count == 2 && box.values[0] == box.values[1] })
    r.record("instance_after_finish", t.threadPriority)
}
