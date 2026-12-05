// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of an array and itself.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q1_itself(_ r: Recorder) {
    let a = strs(["a", "b"])
    r.record("equal", a.isEqual(to: a as! [Any]))
}
