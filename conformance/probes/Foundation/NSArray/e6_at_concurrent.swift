// SPDX-License-Identifier: Apache-2.0
// E6: enumerateObjects(at: the even indexes, options: .concurrent) on 1 to 50: calls and sorted indexes.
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

func probe_Foundation_NSArray_e6_at_concurrent(_ r: Recorder) {
    let a = NSArray(array: Array(1...50))
    let seen = Locked()
    a.enumerateObjects(at: IndexSet(stride(from: 0, to: 50, by: 2)), options: .concurrent, using: { _, i, _ in
        seen.add(i)
    })
    r.record("calls", seen.calls)
    r.record("indexes", seen.indexes.sorted())
}
