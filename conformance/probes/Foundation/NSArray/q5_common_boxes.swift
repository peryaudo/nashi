// SPDX-License-Identifier: Apache-2.0
// Q5: firstObjectCommon(with:) with receiver x1 and other array x2, equal and distinct: which object is answered.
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

func probe_Foundation_NSArray_q5_common_boxes(_ r: Recorder) {
    let x1 = Box(1)
    let x2 = Box(1)
    let c = NSArray(array: [x1]).firstObjectCommon(with: [x2])
    r.record("is_receivers", same(c, x1))
    r.record("is_others", same(c, x2))
}
