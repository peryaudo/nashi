// SPDX-License-Identifier: Apache-2.0
// G2: object(at:) at 1, 3 and 0 of the strings p to t.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_g2_object_at_other(_ r: Recorder) {
    let a = strs(["p", "q", "r", "s", "t"])
    r.record("values", [1, 3, 0].map { text(a.object(at: $0)) })
}
