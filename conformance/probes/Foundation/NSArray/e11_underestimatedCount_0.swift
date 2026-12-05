// SPDX-License-Identifier: Apache-2.0
// E11: underestimatedCount of an array of 0 numbers.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e11_underestimatedCount_0(_ r: Recorder) {
    let a = NSArray(array: Array(0..<0))
    r.record("value", a.underestimatedCount)
}
