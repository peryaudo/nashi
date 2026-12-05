// SPDX-License-Identifier: Apache-2.0
// I11: indexesOfObjects(at: {3, 9}) on 1 to 5: indexes handed over and result. May end the process.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The members of an index set in ascending order.
private func members(_ s: IndexSet) -> [Int] { Array(s) }

func probe_Foundation_NSArray_i11_indexesOfObjects_at_beyond(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var seen: [Int] = []
    let s = a.indexesOfObjects(at: IndexSet([3, 9]), options: [], passingTest: { _, idx, _ in
        seen.append(idx)
        return true
    })
    r.record("members", members(s))
    r.record("indexes", seen)
}
