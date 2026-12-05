// SPDX-License-Identifier: Apache-2.0
// E11: underestimatedCount of an array of 1000 numbers.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_e11_underestimatedCount_1000(_ r: Recorder) {
    let a = NSArray(array: Array(0..<1000))
    r.record("value", a.underestimatedCount)
}
