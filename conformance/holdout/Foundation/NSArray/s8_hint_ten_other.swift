// SPDX-License-Identifier: Apache-2.0
// S8: sortedArrayHint of seven strings: count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_s8_hint_ten_other(_ r: Recorder) {
    r.record("count", strs(["a", "b", "c", "d", "e", "f", "g"]).sortedArrayHint.count)
}
