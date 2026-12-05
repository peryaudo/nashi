// SPDX-License-Identifier: Apache-2.0
// E11: underestimatedCount of an array of 7 strings.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e11_underestimatedCount_3_other(_ r: Recorder) {
    let a = strs(["a", "b", "c", "d", "e", "f", "g"])
    r.record("value", a.underestimatedCount)
}
