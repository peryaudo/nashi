// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(options: [.concurrent, .reverse]) on the numbers 1 to 8: calls and members.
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

func probe_Foundation_NSSet_e3_concurrent_reverse(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    let seen = Locked()
    s.enumerateObjects(options: [.concurrent, .reverse], using: { x, _ in seen.add(x) })
    r.record("calls", seen.calls)
    r.record("members", seen.ints.sorted())
}
