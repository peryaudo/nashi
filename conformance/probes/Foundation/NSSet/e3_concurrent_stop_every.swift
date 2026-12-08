// SPDX-License-Identifier: Apache-2.0
// E3: .concurrent with the stop flag set in every call, on a set of five: whether the number of calls is from 1 to 5.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// Values gathered from block calls that may run at once, behind a lock.
private final class Locked {
    let lock = NSLock()
    var calls = 0
    var strings: [String] = []
    var ints: [Int] = []
    func add(_ o: Any) {
        lock.lock()
        calls += 1
        if let s = o as? String { strings.append(s) }
        if let n = o as? NSNumber { ints.append(n.intValue) }
        lock.unlock()
    }
}

func probe_Foundation_NSSet_e3_concurrent_stop_every(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5])
    let seen = Locked()
    s.enumerateObjects(options: .concurrent, using: { x, stop in
        seen.add(x)
        stop.pointee = true
    })
    r.record("between_1_and_5", seen.calls >= 1 && seen.calls <= 5)
}
