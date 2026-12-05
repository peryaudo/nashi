// SPDX-License-Identifier: Apache-2.0
// I3: index(of:in:) with the empty range at the end, (4, 0), on four elements. May end the process.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i3_index_of_in_empty_at_end(_ r: Recorder) {
    let a = strs(["a", "b", "a", "b"])
    let i = a.index(of: "a", in: NSRange(location: 4, length: 0))
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
