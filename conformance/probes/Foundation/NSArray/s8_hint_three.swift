// SPDX-License-Identifier: Apache-2.0
// S8: sortedArrayHint of the numbers 1, 2, 3: count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_s8_hint_three(_ r: Recorder) {
    r.record("count", nums([1, 2, 3]).sortedArrayHint.count)
}
