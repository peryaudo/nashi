// SPDX-License-Identifier: Apache-2.0
// T29: detachNewThreadSelector(_:toTarget:with: nil): the target's method runs once and receives
// nil.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var probeThread: Thread?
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
        let notMain = !Thread.isMainThread
        box.change {
            box.runs += 1
            box.checks = [notMain, current !== box.probeThread, (argument as AnyObject?) === box.argument]
            box.argumentIsNil = argument == nil
        }
    }
}

func probe_Foundation_Threading_t29_detach_selector_nil(_ r: Recorder) {
    let box = Box()
    let target = Target(box: box)
    box.change { box.probeThread = Thread.current }
    Thread.detachNewThreadSelector(#selector(Target.run(_:)), toTarget: target, with: nil)
    _ = box.waitFor { box.runs >= 1 }
    _ = box.waitFor(0.05) { box.runs > 1 }
    r.record("runs", box.read { box.runs })
    r.record("argument_is_nil", box.read { box.argumentIsNil })
}
