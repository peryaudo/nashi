// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(options: .concurrent) on 1 to 50 with the stop flag set on the first call: whether the calls are 1 to 50.
import Foundation
import ProbeKit

/// Values gathered from block calls that may run at once, behind a lock.
private final class Locked {
    let lock = NSLock()
    var calls = 0
    var indexes: [Int] = []
    var agree = true
    func add(_ index: Int, _ matches: Bool = true) {
        lock.lock()
        calls += 1
        indexes.append(index)
        if !matches { agree = false }
        lock.unlock()
    }
}

func probe_Foundation_NSArray_e3_concurrent_stop(_ r: Recorder) {
    let a = NSArray(array: Array(1...50))
    let seen = Locked()
    a.enumerateObjects(options: .concurrent, using: { _, i, stop in
        seen.add(i)
        stop.pointee = true
    })
    r.record("within", seen.calls >= 1 && seen.calls <= 50)
}
