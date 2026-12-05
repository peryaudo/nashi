// SPDX-License-Identifier: Apache-2.0
// K11: value(forKey:) bound to a constant of type Any (not optional): whether it is an NSArray.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_k11_value_forKey_type(_ r: Recorder) {
    let x: Any = strs(["a"]).value(forKey: "length")
    r.record("is_array", x is NSArray)
}
