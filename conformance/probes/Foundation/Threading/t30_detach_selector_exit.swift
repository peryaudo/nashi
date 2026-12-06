// SPDX-License-Identifier: Apache-2.0
// T30: a thread detached with a selector, once its method returned: is NSThreadWillExit posted
// with that thread as object (count), and does the observer run on it? Deliveries for other
// threads of the host are neither counted nor recorded.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var runs = 0
    var deliveries = 0
    var onThread = false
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
            box.thread = current
            box.runs += 1
        }
    }
}

func probe_Foundation_Threading_t30_detach_selector_exit(_ r: Recorder) {
    let box = Box()
    let target = Target(box: box)
    let center = NotificationCenter.default
    let token = center.addObserver(forName: .NSThreadWillExit, object: nil, queue: nil) { note in
        let current = Thread.current
        box.change {
            guard let thread = box.thread, (note.object as AnyObject?) === thread else { return }
            box.deliveries += 1
            box.onThread = current === thread
        }
    }
    Thread.detachNewThreadSelector(#selector(Target.run(_:)), toTarget: target, with: nil)
    _ = box.waitFor { box.deliveries >= 1 }
    _ = box.waitFor(0.05) { box.deliveries > 1 }
    center.removeObserver(token)
    r.record("runs", box.read { box.runs })
    r.record("deliveries", box.read { box.deliveries })
    r.record("observer_on_exiting_thread", box.read { box.onThread })
}
