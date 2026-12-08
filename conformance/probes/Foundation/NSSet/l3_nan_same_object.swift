// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is NSNumber(value: Double.nan), asked with the same object.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l3_nan_same_object(_ r: Recorder) {
    let n = NSNumber(value: Double.nan)
    let s = NSSet(array: [n])
    r.record("contains", s.contains(n))
}
