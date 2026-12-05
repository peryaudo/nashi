// SPDX-License-Identifier: Apache-2.0
// Q7: mutableCopy() of an immutable array of two boxes: mutable, not the very receiver, elements, counts after removeAllObjects() on the copy.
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

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

func probe_Foundation_NSArray_q7_mutableCopy_immutable_other(_ r: Recorder) {
    let boxes = [Box(5), Box(6)]
    let a = NSArray(array: boxes)
    let c = a.mutableCopy() as AnyObject
    r.record("mutable", isMutable(c))
    r.record("identical", c === a)
    r.record("elements", allSame(c as! NSArray, boxes))
    (c as! NSMutableArray).removeAllObjects()
    r.record("copy_count", (c as! NSArray).count)
    r.record("original_count", a.count)
}
