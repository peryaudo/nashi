// SPDX-License-Identifier: Apache-2.0
// C1: NSArray(): count, whether firstObject is nil, whether it is an NSMutableArray.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_c1_nsarray_empty(_ r: Recorder) {
    let a = NSArray()
    r.record("count", a.count)
    r.record("first_is_nil", a.firstObject == nil)
    r.record("mutable", a.isKind(of: NSMutableArray.self))
}
