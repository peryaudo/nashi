// SPDX-License-Identifier: Apache-2.0
// S8: sortedArrayHint of ten numbers: count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_s8_hint_ten(_ r: Recorder) {
    r.record("count", NSArray(array: Array(1...10)).sortedArrayHint.count)
}
