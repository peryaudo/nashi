// SPDX-License-Identifier: Apache-2.0
// I1: index(of: "q") on p, q, r, q, p.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_i1_index_of_b_other(_ r: Recorder) {
    let a = strs(["p", "q", "r", "q", "p"])
    let i = a.index(of: "q")
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
