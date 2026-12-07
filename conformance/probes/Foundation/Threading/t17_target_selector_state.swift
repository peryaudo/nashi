// SPDX-License-Identifier: Apache-2.0
// T17 with isExecuting, isFinished and isMainThread: a thread made with
// init(target:selector:object:) is executing, not finished and not the main thread while its
// target's method runs, and finished and not executing once it has returned.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var runs = 0
    var inside: [Bool] = []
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
        let classMain = Thread.isMainThread
        box.change {
            let t = box.thread
            box.runs += 1
            box.inside = [t?.isExecuting ?? false, t?.isFinished ?? true, t?.isMainThread ?? true, classMain]
        }
    }
}

func probe_Foundation_Threading_t17_target_selector_state(_ r: Recorder) {
    let box = Box()
    let target = Target(box: box)
    let t = Thread(target: target, selector: #selector(Target.run(_:)), object: nil)
    box.change { box.thread = t }
    let before = [t.isExecuting, t.isFinished]
    t.start()
    _ = box.waitFor { box.runs >= 1 }
    let finished = box.waitFor { t.isFinished }
    r.record("before_executing_finished", before)
    r.record("runs", box.read { box.runs })
    r.record("inside_executing_finished_instance_main_class_main", box.read { box.inside })
    r.record("after_finished_executing", [finished, t.isExecuting])
}
