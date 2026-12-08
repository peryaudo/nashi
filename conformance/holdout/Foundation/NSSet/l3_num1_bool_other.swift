// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is NSNumber(value: 0), asked with NSNumber(value: false).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l3_num1_bool_other(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 0)])
    r.record("contains", s.contains(NSNumber(value: false)))
}
