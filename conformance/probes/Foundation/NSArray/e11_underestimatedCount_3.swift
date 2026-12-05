// SPDX-License-Identifier: Apache-2.0
// E11: underestimatedCount of an array of 3 numbers.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e11_underestimatedCount_3(_ r: Recorder) {
    let a = NSArray(array: Array(0..<3))
    r.record("value", a.underestimatedCount)
}
