// SPDX-License-Identifier: Apache-2.0
// T8: threadDictionary read twice is one object; a new thread's dictionary is empty before it
// starts; inside the thread Thread.current.threadDictionary is the dictionary of the thread
// object.
import Foundation
import ProbeKit

private final class Box: @unchecked Sendable {
    let gate = NSCondition()
    var thread: Thread?
    var same = false
    var absent = false
    var done = false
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

func probe_Foundation_Threading_t8_dictionary_identity(_ r: Recorder) {
    let box = Box()
    let t = Thread {
        let inside = Thread.current.threadDictionary
        box.change {
            box.same = inside === box.thread?.threadDictionary
            box.done = true
        }
    }
    box.change { box.thread = t }
    r.record("read_twice_same", t.threadDictionary === t.threadDictionary)
    r.record("count_before_start", t.threadDictionary.count)
    t.start()
    let done = box.waitFor { box.done }
    _ = box.waitFor { t.isFinished }
    r.record("done", done)
    r.record("current_dictionary_is_threads", box.read { box.same })
}
