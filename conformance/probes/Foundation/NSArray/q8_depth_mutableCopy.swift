// SPDX-License-Identifier: Apache-2.0
// Q8: mutableCopy() of an array holding an NSMutableArray: whether the element still is mutable and is the very inner array.
import Foundation
import ProbeKit

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

func probe_Foundation_NSArray_q8_depth_mutableCopy(_ r: Recorder) {
    let inner = NSMutableArray(array: ["s"])
    let a = NSArray(array: [inner])
    let c = a.mutableCopy() as! NSArray
    r.record("element_mutable", isMutable(c.object(at: 0)))
    r.record("element_identical", same(c.object(at: 0), inner))
}
