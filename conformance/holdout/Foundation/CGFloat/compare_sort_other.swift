// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compare_sort_other(_ r: Recorder) {
    let values: [CGFloat] = [0.1, -0.1, 1e-300, -.infinity, 0.0, 7]
    r.record("sorted", values.sorted().map { String(Double(bitPattern: UInt64($0.bitPattern))) })
}
