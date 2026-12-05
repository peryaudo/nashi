// SPDX-License-Identifier: Apache-2.0
// C2: NSArray(object:) with an NSArray of three as the object: the count (one element, not spread).
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_c2_object_array(_ r: Recorder) {
    let inner = nums([1, 2, 3])
    let a = NSArray(object: inner)
    r.record("count", a.count)
    r.record("identical", same(a.object(at: 0), inner))
}
