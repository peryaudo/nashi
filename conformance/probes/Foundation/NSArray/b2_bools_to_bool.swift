// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of the booleans true, false cast as? [Bool]: the values.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_bools_to_bool(_ r: Recorder) {
    let a = NSArray(array: [true, false])
    r.record("values", a as? [Bool])
}
