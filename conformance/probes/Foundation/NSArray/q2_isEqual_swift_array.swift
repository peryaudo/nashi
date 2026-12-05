// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of an array with the equal contents as a Swift [Any] passed as Any.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q2_isEqual_swift_array(_ r: Recorder) {
    let s: [Any] = ["a", "b"]
    r.record("equal", strs(["a", "b"]).isEqual(s as Any))
}
