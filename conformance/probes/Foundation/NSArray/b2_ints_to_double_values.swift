// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of the Ints 1, 2, 3 cast as? [Double]: the values.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_b2_ints_to_double_values(_ r: Recorder) {
    r.record("values", nums([1, 2, 3]) as? [Double])
}
