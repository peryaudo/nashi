// SPDX-License-Identifier: Apache-2.0
// Q6: copy() of an NSMutableArray of two boxes: mutable or not, the very array or not, elements, and its count after the original is emptied.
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

func probe_Foundation_NSArray_q6_copy_mutable_other(_ r: Recorder) {
    let boxes = [Box(7), Box(8)]
    let m = NSMutableArray(array: boxes)
    let c = m.copy() as AnyObject
    r.record("mutable", isMutable(c))
    r.record("identical", c === m)
    r.record("elements", allSame(c as! NSArray, boxes))
    m.removeAllObjects()
    r.record("count_after", (c as! NSArray).count)
}
