// SPDX-License-Identifier: Apache-2.0
// T37: the state of a thread as its NSThreadWillExit observer runs (after Thread.exit() in its
// block): isExecuting, isFinished, isCancelled read inside the observer.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var deliveries = 0
    var state: [Bool] = []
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

func probe_Foundation_Threading_t37_exit_state(_ r: Recorder) {
    let box = Box()
    let center = NotificationCenter.default
    let t = Thread {
        Thread.exit()
    }
    box.change { box.thread = t }
    let token = center.addObserver(forName: .NSThreadWillExit, object: t, queue: nil) { _ in
        box.change {
            box.deliveries += 1
            if let thread = box.thread {
                box.state = [thread.isExecuting, thread.isFinished, thread.isCancelled]
            }
        }
    }
    t.start()
    let finished = box.waitFor { t.isFinished }
    center.removeObserver(token)
    r.record("deliveries", box.read { box.deliveries })
    r.record("executing_finished_cancelled_in_observer", box.read { box.state })
    r.record("finished", finished)
}
