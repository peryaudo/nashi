// SPDX-License-Identifier: Apache-2.0
// C7: copyItems: false on an array holding a mutable array holding a mutable array: mutability and identity of each level.
import Foundation
import ProbeKit

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

func probe_Foundation_NSArray_c7_depth_copyItems_false(_ r: Recorder) {
    let deepest = NSMutableArray(array: ["s"])
    let inner = NSMutableArray(array: [deepest])
    let a = NSArray(array: [inner], copyItems: false)
    let element = a.object(at: 0)
    r.record("element_mutable", isMutable(element))
    r.record("element_identical", same(element, inner))
    let level2 = (element as? NSArray)?.firstObject
    r.record("level2_mutable", isMutable(level2))
    r.record("level2_identical", same(level2, deepest))
}
