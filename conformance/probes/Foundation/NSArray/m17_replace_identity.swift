// SPDX-License-Identifier: Apache-2.0
// M17: replaceObject(at:with:) on boxes: whether the element afterwards is the very new box.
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

func probe_Foundation_NSArray_m17_replace_identity(_ r: Recorder) {
    let m = NSMutableArray(array: [Box(1), Box(2)])
    let fresh = Box(2)
    m.replaceObject(at: 1, with: fresh)
    r.record("identical", same(m.object(at: 1), fresh))
}
