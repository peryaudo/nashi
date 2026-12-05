// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) with an NSArray as the object: how much the count grows.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_m1_add_array(_ r: Recorder) {
    let m = mstrs(["a"])
    m.add(strs(["x", "y", "z"]))
    r.record("count", m.count)
}
