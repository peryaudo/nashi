// SPDX-License-Identifier: Apache-2.0
// G2: on an array of boxes, whether a[1] and a.object(at: 1) are the very same object.
import Foundation
import ProbeKit

/// An object of the probe's own: equal to another Box with the same v, whatever its tag; it counts the isEqual(_:) calls it receives.
private final class Box: NSObject {
    let v: Int
    let tag: Int
    var eqCalls = 0
    init(_ v: Int, tag: Int = 0) {
        self.v = v
        self.tag = tag
    }
    override func isEqual(_ object: Any?) -> Bool {
        eqCalls += 1
        guard let other = object as? Box else { return false }
        return other.v == v
    }
    override var hash: Int { v }
}

/// Whether an element is the very object given.
private func same(_ x: Any?, _ y: AnyObject) -> Bool { (x as AnyObject?) === y }

func probe_Foundation_NSArray_g2_subscript_identity(_ r: Recorder) {
    let boxes = [Box(1), Box(2), Box(3)]
    let a = NSArray(array: boxes)
    r.record("same", (a[1] as AnyObject) === (a.object(at: 1) as AnyObject))
    r.record("is_box", same(a[1], boxes[1]))
}
