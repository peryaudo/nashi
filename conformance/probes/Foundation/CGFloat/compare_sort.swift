// SPDX-License-Identifier: Apache-2.0
// sorted() orders signed zeros and infinities.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compare_sort(_ r: Recorder) {
    let values: [CGFloat] = [3, -1, 0.5, -0.0, 0, .infinity, -.infinity, -2.5]
    r.record("sorted", values.sorted().map { String(Double(bitPattern: UInt64($0.bitPattern))) })
}
