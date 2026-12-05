// SPDX-License-Identifier: Apache-2.0
// K11: firstObject bound to a constant of type Any?: whether it is nil.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_k11_firstObject_type(_ r: Recorder) {
    let x: Any? = strs(["a"]).firstObject
    r.record("is_nil", x == nil)
}
