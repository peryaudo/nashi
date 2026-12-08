// SPDX-License-Identifier: Apache-2.0
// C11: init(array:) with 1, 1.0 and true as NSNumbers: count and which of them is kept (identity).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c11_numbers_equal_across_types(_ r: Recorder) {
    let one = NSNumber(value: 1), oneD = NSNumber(value: 1.0), yes = NSNumber(value: true)
    let s = NSOrderedSet(array: [one, oneD, yes])
    r.record("count", s.count)
    let kept = s.firstObject as AnyObject?
    r.record("kept_is", [kept === one, kept === oneD, kept === yes])
}
