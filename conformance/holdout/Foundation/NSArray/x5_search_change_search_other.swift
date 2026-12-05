// SPDX-License-Identifier: Apache-2.0
// X5: index(of: "r") on p, q, r before and after insert("z", at: 3) and after remove("q").
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_x5_search_change_search_other(_ r: Recorder) {
    let m = mstrs(["p", "q", "r"])
    r.record("before", found(m.index(of: "r")))
    m.insert("z", at: 3)
    r.record("after_insert", found(m.index(of: "r")))
    m.remove("q")
    r.record("after_remove", found(m.index(of: "r")))
}
