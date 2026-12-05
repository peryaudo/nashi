// SPDX-License-Identifier: Apache-2.0
// X5: index(of: "c") on a, b, c before and after insert("z", at: 0) and after remove("a").
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_x5_search_change_search(_ r: Recorder) {
    let m = mstrs(["a", "b", "c"])
    r.record("before", found(m.index(of: "c")))
    m.insert("z", at: 0)
    r.record("after_insert", found(m.index(of: "c")))
    m.remove("a")
    r.record("after_remove", found(m.index(of: "c")))
}
