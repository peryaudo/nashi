// SPDX-License-Identifier: Apache-2.0
// C4: init(array:) with NSNumber(value: 7) and NSNumber(value: 7.0): count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c4_int_double_other(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 7), NSNumber(value: 7.0)])
    r.record("count", s.count)
}
