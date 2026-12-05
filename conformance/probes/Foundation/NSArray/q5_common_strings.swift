// SPDX-License-Identifier: Apache-2.0
// Q5: firstObjectCommon(with:) of a, b, c with c, b.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_q5_common_strings(_ r: Recorder) {
    r.record("common", text(strs(["a", "b", "c"]).firstObjectCommon(with: ["c", "b"])))
}
