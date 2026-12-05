// SPDX-License-Identifier: Apache-2.0
// K5: NSArray(objects:count:) with an optional pointer (buffer.baseAddress): the count and the identity of each element.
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

func probe_Foundation_NSArray_k5_nsarray_optional_pointer(_ r: Recorder) {
    let boxes = [Box(1), Box(2), Box(3)]
    let objects: [AnyObject] = boxes
    let a = objects.withUnsafeBufferPointer { NSArray(objects: $0.baseAddress, count: 3) }
    r.record("count", a.count)
    r.record("identical", allSame(a, boxes))
}
