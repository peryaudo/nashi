// SPDX-License-Identifier: Apache-2.0
// T20: Thread.exit() in a block (3 step(s) before it) ends the thread before the code after it;
// NSThreadWillExit is posted once to the default center with the thread as object and no user
// info, on the exiting thread.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var first = 0
    var second = false
    var deliveries = 0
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

func probe_Foundation_Threading_t20_exit_notification_other(_ r: Recorder) {
    let box = Box()
    let center = NotificationCenter.default
    let t = Thread {
        for _ in 0..<3 { box.change { box.first += 1 } }
        Thread.exit()
        box.change { box.second = true }
    }
    box.change { box.thread = t }
    let token = center.addObserver(forName: .NSThreadWillExit, object: t, queue: nil) { note in
        let current = Thread.current
        box.change {
            box.deliveries += 1
            box.inside = [current === box.thread, (note.object as AnyObject?) === box.thread, note.userInfo == nil]
        }
    }
    t.start()
    let finished = box.waitFor { t.isFinished }
    center.removeObserver(token)
    r.record("steps_before_exit", box.read { box.first })
    r.record("ran_after_exit", box.read { box.second })
    r.record("deliveries", box.read { box.deliveries })
    r.record("on_thread_object_no_user_info", box.read { box.inside })
    r.record("finished", finished)
}
