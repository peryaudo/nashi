// SPDX-License-Identifier: Apache-2.0
// I11: indexOfObject(at: {3, 9}) on 1 to 5: indexes handed over and result. May end the process.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i11_indexOfObject_at_beyond(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var seen: [Int] = []
    let i = a.indexOfObject(at: IndexSet([3, 9]), options: [], passingTest: { _, idx, _ in
        seen.append(idx)
        return false
    })
    r.record("not_found", i == NSNotFound)
    r.record("indexes", seen)
}
