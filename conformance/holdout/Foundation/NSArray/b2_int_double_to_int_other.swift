// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of 7 and 0.75 cast as? [Int]: the values.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_int_double_to_int_other(_ r: Recorder) {
    let a = NSArray(array: [7, 0.75] as [Any])
    r.record("values", a as? [Int])
}
