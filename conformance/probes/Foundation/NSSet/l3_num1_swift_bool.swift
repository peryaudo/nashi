// SPDX-License-Identifier: Apache-2.0
// L3: contains on a set whose one member is NSNumber(value: 1), asked with true.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_l3_num1_swift_bool(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    r.record("contains", s.contains(true))
}
