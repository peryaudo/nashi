// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of an NSMutableArray and an NSArray of the same contents.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// An NSMutableArray made with init(array:) from Swift strings.
private func mstrs(_ s: [String]) -> NSMutableArray { NSMutableArray(array: s) }

func probe_Foundation_NSArray_q1_mutable_and_immutable(_ r: Recorder) {
    let m = mstrs(["a", "b"])
    let a = strs(["a", "b"])
    r.record("equal", m.isEqual(to: a as! [Any]))
}
