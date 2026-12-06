// SPDX-License-Identifier: Apache-2.0
// A6: two keys set before start() in the threadDictionary of an unstarted Thread(block:), kept by
// the probe: are they there inside the thread, is the dictionary the same object inside, and what
// do the kept dictionary and the thread's dictionary hold after the thread finished?
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var dictionary: NSMutableDictionary?
    var holds: [Bool] = []
    var same = false
    var ran = false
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

func probe_Foundation_Threading_a6_dictionary_life_other(_ r: Recorder) {
    let box = Box()
    let keys = ["probe.Threading.a6_dictionary_life_other.1", "probe.Threading.a6_dictionary_life_other.2"]
    let t = Thread {
        let current = Thread.current.threadDictionary
        box.change {
            box.holds = keys.map { current[$0] != nil }
            box.same = current === box.dictionary
            box.ran = true
        }
    }
    let d = t.threadDictionary
    for key in keys { d[key] = NSNumber(value: true) }
    box.change { box.dictionary = d }
    t.start()
    let ran = box.waitFor { box.ran }
    let finished = box.waitFor { t.isFinished }
    r.record("ran", ran)
    r.record("inside_holds_keys", box.read { box.holds })
    r.record("inside_same_dictionary", box.read { box.same })
    r.record("finished", finished)
    r.record("kept_count_after", d.count)
    r.record("thread_count_after", t.threadDictionary.count)
    r.record("same_dictionary_after", t.threadDictionary === d)
}
