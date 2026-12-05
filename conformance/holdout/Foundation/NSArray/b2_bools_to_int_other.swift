// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of the booleans false, true, true cast as? [Int]: the values.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_bools_to_int_other(_ r: Recorder) {
    let a = NSArray(array: [false, true, true])
    r.record("values", a as? [Int])
}
