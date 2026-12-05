// SPDX-License-Identifier: Apache-2.0
// I11 bound: enumerateObjects(at: {3, 4}) on 1 to 5: indexes handed over.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_i11_enumerate_at_inside(_ r: Recorder) {
    let a = nums([1, 2, 3, 4, 5])
    var seen: [Int] = []
    a.enumerateObjects(at: IndexSet([3, 4]), options: [], using: { _, idx, _ in
        seen.append(idx)
    })
    r.record("indexes", seen)
}
