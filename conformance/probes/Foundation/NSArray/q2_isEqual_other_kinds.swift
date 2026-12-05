// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of an array with a string, with NSNull() and with nil.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q2_isEqual_other_kinds(_ r: Recorder) {
    let a = strs(["a"])
    r.record("string", a.isEqual("a"))
    r.record("null", a.isEqual(NSNull()))
    r.record("nil", a.isEqual(nil))
}
