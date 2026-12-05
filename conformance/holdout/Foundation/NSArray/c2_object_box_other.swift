// SPDX-License-Identifier: Apache-2.0
// C2: NSArray(object:) with a string object: the count and whether the element is the very object.
import Foundation
import ProbeKit

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_c2_object_box_other(_ r: Recorder) {
    let s = NSMutableString(string: "q")
    let a = NSArray(object: s)
    r.record("count", a.count)
    r.record("identical", same(a.object(at: 0), s))
}
