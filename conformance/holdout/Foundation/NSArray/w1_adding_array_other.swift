// SPDX-License-Identifier: Apache-2.0
// W1: adding(_:) with an empty NSArray as the object: the result's count (not spread).
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_w1_adding_array_other(_ r: Recorder) {
    let a = strs(["p", "q", "r"])
    r.record("count", a.adding(NSArray()).count)
}
