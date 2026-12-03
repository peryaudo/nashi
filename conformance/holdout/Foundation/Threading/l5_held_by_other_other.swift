// SPDX-License-Identifier: Apache-2.0
// L5: a NSLock held by a thread of the probe: try(), lock(before: Date.distantPast) and
// lock(before:) 0.03 seconds ahead from the probe's thread are false; after the holder unlocked,
// try() is true.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var locked = false
    var release = false
    var unlocked = false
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

func probe_Foundation_Threading_l5_held_by_other_other(_ r: Recorder) {
    let lock = NSLock()
    let box = Box()
    let holder = Thread {
        lock.lock()
        box.change { box.locked = true }
        _ = box.waitFor { box.release }
        lock.unlock()
        box.change { box.unlocked = true }
    }
    holder.start()
    let locked = box.waitFor { box.locked }
    let tried = lock.try()
    if tried { lock.unlock() }
    let past = lock.lock(before: Date.distantPast)
    if past { lock.unlock() }
    let soon = lock.lock(before: Date(timeIntervalSinceNow: 0.03))
    if soon { lock.unlock() }
    box.change { box.release = true }
    let unlocked = box.waitFor { box.unlocked }
    let after = lock.try()
    if after { lock.unlock() }
    r.record("holder_locked", locked)
    r.record("while_held", [tried, past, soon])
    r.record("holder_unlocked", unlocked)
    r.record("after_release", after)
}
