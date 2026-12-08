// SPDX-License-Identifier: Apache-2.0
// C11: init(array:) with 1, 1.0 and true as NSNumbers: count.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c11_numbers_equal_across_types(_ r: Recorder) {
    let s = NSOrderedSet(array: [NSNumber(value: 1), NSNumber(value: 1.0), NSNumber(value: true)])
    r.record("count", s.count)
    r.record("first_double", (s.firstObject as? NSNumber)?.doubleValue ?? -1)
}
