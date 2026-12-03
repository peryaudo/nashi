// SPDX-License-Identifier: Apache-2.0
// T8: a key the probe set in its own thread's dictionary is absent from the dictionary of a thread
// of its own; a value that thread set in its dictionary is read by the probe after the thread
// finished.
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

func probe_Foundation_Threading_t8_dictionary_per_thread_other(_ r: Recorder) {
    let box = Box()
    let key = "probe.Threading.t8_dictionary_per_thread_other"
    let insideKey = key + ".inside"
    Thread.current.threadDictionary[key] = "outside"
    let t = Thread {
        let dictionary = Thread.current.threadDictionary
        let absent = dictionary[key] == nil
        dictionary[insideKey] = 5
        box.change { box.absent = absent; box.done = true }
    }
    t.start()
    let done = box.waitFor { box.done }
    let finished = box.waitFor { t.isFinished }
    Thread.current.threadDictionary.removeObject(forKey: key)
    r.record("done", [done, finished])
    r.record("outside_key_absent_inside", box.read { box.absent })
    r.record("inside_value_read_after", t.threadDictionary[insideKey] as? Int)
    r.record("outside_key_absent_in_thread_after", t.threadDictionary[key] == nil)
}
