// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of an array with an equal NSArray.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_q2_isEqual_nsarray(_ r: Recorder) {
    r.record("equal", strs(["a", "b"]).isEqual(strs(["a", "b"])))
}
