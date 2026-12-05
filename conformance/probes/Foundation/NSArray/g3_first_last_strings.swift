// SPDX-License-Identifier: Apache-2.0
// G3: firstObject and lastObject of the strings a to e.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_g3_first_last_strings(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e"])
    r.record("first", text(a.firstObject))
    r.record("last", text(a.lastObject))
}
