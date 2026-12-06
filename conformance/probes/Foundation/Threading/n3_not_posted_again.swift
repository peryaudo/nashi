// SPDX-License-Identifier: Apache-2.0
// N3: once the process has detached a thread, starting another Thread(block:) and calling
// Thread.detachNewThread(_:) posts neither NSWillBecomeMultiThreaded nor
// NSDidBecomeSingleThreaded (delivery counts to observers with object nil).
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var counts = [0, 0]
    var ran = [false, false]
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

func probe_Foundation_Threading_n3_not_posted_again(_ r: Recorder) {
    let box = Box()
    let center = NotificationCenter.default
    let earlier = Thread {}
    earlier.start()
    _ = box.waitFor { earlier.isFinished }
    let will = center.addObserver(forName: .NSWillBecomeMultiThreaded, object: nil, queue: nil) { _ in
        box.change { box.counts[0] += 1 }
    }
    let did = center.addObserver(forName: .NSDidBecomeSingleThreaded, object: nil, queue: nil) { _ in
        box.change { box.counts[1] += 1 }
    }
    let t = Thread { box.change { box.ran[0] = true } }
    t.start()
    Thread.detachNewThread { box.change { box.ran[1] = true } }
    let ran = box.waitFor { box.ran[0] && box.ran[1] }
    let finished = box.waitFor { t.isFinished }
    _ = box.waitFor(0.05) { false }
    center.removeObserver(will)
    center.removeObserver(did)
    r.record("both_ran", ran)
    r.record("started_finished", finished)
    r.record("will_become_multithreaded_deliveries", box.read { box.counts[0] })
    r.record("did_become_single_threaded_deliveries", box.read { box.counts[1] })
}
