// SPDX-License-Identifier: Apache-2.0
// C2: NSArray(object:) with a box: the count and whether the element is the very box.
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

func probe_Foundation_NSArray_c2_object_box(_ r: Recorder) {
    let box = Box(1)
    let a = NSArray(object: box)
    r.record("count", a.count)
    r.record("identical", same(a.object(at: 0), box))
}
