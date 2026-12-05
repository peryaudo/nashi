// SPDX-License-Identifier: Apache-2.0
// I2: index(of: "a", in: (0, 0)) on a, b, a, b.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i2_index_of_in_empty_0_0(_ r: Recorder) {
    let a = strs(["a", "b", "a", "b"])
    let i = a.index(of: "a", in: NSRange(location: 0, length: 0))
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
