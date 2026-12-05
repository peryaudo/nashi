// SPDX-License-Identifier: Apache-2.0
// Q4: whether hash equals count for arrays of 1, 7 and 64 strings.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q4_hash_is_count_other(_ r: Recorder) {
    let one = strs(["a"])
    let seven = strs(["a", "b", "c", "d", "e", "f", "g"])
    let many = NSArray(array: (0..<64).map { "s\($0)" })
    r.record("one", one.hash == one.count)
    r.record("seven", seven.hash == seven.count)
    r.record("many", many.hash == many.count)
}
