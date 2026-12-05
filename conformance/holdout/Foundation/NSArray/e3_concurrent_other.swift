// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(options: .concurrent) on 1 to 30: calls, sorted indexes, whether each element was the one at its index.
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

func probe_Foundation_NSArray_e3_concurrent_other(_ r: Recorder) {
    let a = NSArray(array: Array(1...30))
    let seen = Locked()
    a.enumerateObjects(options: .concurrent, using: { x, i, _ in
        seen.add(i, (x as! NSNumber).intValue == i + 1)
    })
    r.record("calls", seen.calls)
    r.record("indexes", seen.indexes.sorted())
    r.record("agree", seen.agree)
}
