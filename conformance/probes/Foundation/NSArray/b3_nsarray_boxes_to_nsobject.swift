// SPDX-License-Identifier: Apache-2.0
// B3: an NSArray of boxes cast to [NSObject] and to [Box]: identity.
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

func probe_Foundation_NSArray_b3_nsarray_boxes_to_nsobject(_ r: Recorder) {
    let boxes = [Box(1), Box(2)]
    let a = NSArray(array: boxes)
    let o = a as? [NSObject]
    let b = a as? [Box]
    r.record("nsobject", o.map { x in x.indices.map { x[$0] === boxes[$0] } })
    r.record("box", b.map { x in x.indices.map { x[$0] === boxes[$0] } })
}
