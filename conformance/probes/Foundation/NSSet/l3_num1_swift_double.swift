// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is NSNumber(value: 1), asked with 1.0.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l3_num1_swift_double(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    r.record("contains", s.contains(1.0))
}
