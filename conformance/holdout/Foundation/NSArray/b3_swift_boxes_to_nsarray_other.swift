// SPDX-License-Identifier: Apache-2.0
// B3: a Swift [Box] of two cast to NSArray, and back with as! [Box]: identity of each element.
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

/// Whether the elements of an NSArray are, in order, the very objects given.
private func allSame(_ a: NSArray, _ objects: [AnyObject]) -> [Bool] {
    (0..<a.count).map { $0 < objects.count && (a.object(at: $0) as AnyObject) === objects[$0] }
}

func probe_Foundation_NSArray_b3_swift_boxes_to_nsarray_other(_ r: Recorder) {
    let boxes = [Box(8), Box(9)]
    let a = boxes as NSArray
    r.record("to_nsarray", allSame(a, boxes))
    let back = a as! [Box]
    r.record("back", back.indices.map { back[$0] === boxes[$0] })
}
