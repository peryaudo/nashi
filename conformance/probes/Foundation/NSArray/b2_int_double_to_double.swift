// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of 1 and 2.5 cast as? [Double]: the values.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_int_double_to_double(_ r: Recorder) {
    let a = NSArray(array: [1, 2.5] as [Any])
    r.record("values", a as? [Double])
}
