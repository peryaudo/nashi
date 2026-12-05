// SPDX-License-Identifier: Apache-2.0
// E4: enumerateObjects(options: [.concurrent, .reverse]) on 1 to 50: calls and sorted indexes.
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

func probe_Foundation_NSArray_e4_concurrent_reverse(_ r: Recorder) {
    let a = NSArray(array: Array(1...50))
    let seen = Locked()
    a.enumerateObjects(options: [.concurrent, .reverse], using: { _, i, _ in
        seen.add(i)
    })
    r.record("calls", seen.calls)
    r.record("indexes", seen.indexes.sorted())
}
