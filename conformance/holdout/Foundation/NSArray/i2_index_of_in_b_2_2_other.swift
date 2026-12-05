// SPDX-License-Identifier: Apache-2.0
// I2: index(of: "q", in: (2, 3)) on p, q, r, q, p.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i2_index_of_in_b_2_2_other(_ r: Recorder) {
    let a = strs(["p", "q", "r", "q", "p"])
    let i = a.index(of: "q", in: NSRange(location: 2, length: 3))
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
