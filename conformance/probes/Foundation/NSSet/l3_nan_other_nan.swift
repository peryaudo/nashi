// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is NSNumber(value: Double.nan), asked with NSNumber(value: Double.nan).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l3_nan_other_nan(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: Double.nan)])
    r.record("contains", s.contains(NSNumber(value: Double.nan)))
}
