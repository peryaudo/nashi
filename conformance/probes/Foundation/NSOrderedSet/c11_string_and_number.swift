// SPDX-License-Identifier: Apache-2.0
// C11: init(array:) with "1" and the number 1: count.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c11_string_and_number(_ r: Recorder) {
    let s = NSOrderedSet(array: ["1", NSNumber(value: 1)])
    r.record("count", s.count)
}
