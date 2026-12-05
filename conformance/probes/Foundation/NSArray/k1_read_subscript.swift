// SPDX-License-Identifier: Apache-2.0
// K1: reading a[0] on an NSArray: the element answered.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_k1_read_subscript(_ r: Recorder) {
    let a = strs(["a", "b"])
    let x = a[0]
    r.record("value", text(x))
}
