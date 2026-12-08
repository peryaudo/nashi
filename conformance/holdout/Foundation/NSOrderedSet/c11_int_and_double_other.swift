// SPDX-License-Identifier: Apache-2.0
// C11: init(array:) with the numbers 2 and 2.0: count.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c11_int_and_double_other(_ r: Recorder) {
    let s = NSOrderedSet(array: [NSNumber(value: 2), NSNumber(value: 2.0)])
    r.record("count", s.count)
}
