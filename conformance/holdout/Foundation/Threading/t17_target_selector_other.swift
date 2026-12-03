// SPDX-License-Identifier: Apache-2.0
// T17 with other inputs: init(target:selector:object:) with an NSString object made at run time:
// start() calls the method once on the new thread with that object.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
    var thread: Thread?
    var argument: NSObject?
    var runs = 0
    var checks: [Bool] = []
    var argumentIsNil = false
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

private final class Target: NSObject {
    let box: Box
    init(box: Box) {
        self.box = box
        super.init()
    }
    @objc func run(_ argument: Any?) {
        let current = Thread.current
        box.change {
            box.runs += 1
            box.checks = [current !== box.probeThread, current === box.thread, (argument as AnyObject?) === box.argument]
            box.argumentIsNil = argument == nil
        }
    }
}

func probe_Foundation_Threading_t17_target_selector_other(_ r: Recorder) {
    let box = Box()
    let target = Target(box: box)
    let argument: NSObject = NSString(string: "probe.Threading.t17.other")
    let t = Thread(target: target, selector: #selector(Target.run(_:)), object: argument)
    box.change {
        box.probeThread = Thread.current
        box.thread = t
        box.argument = argument
    }
    t.start()
    _ = box.waitFor { box.runs >= 1 }
    let finished = box.waitFor { t.isFinished }
    _ = box.waitFor(0.05) { box.runs > 1 }
    r.record("runs", box.read { box.runs })
    r.record("not_probe_is_thread_same_argument", box.read { box.checks })
    r.record("argument_is_nil", box.read { box.argumentIsNil })
    r.record("finished", finished)
    _ = argument
}
