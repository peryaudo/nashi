// SPDX-License-Identifier: Apache-2.0
// C12: one object entered three times among others: count, index(of:), and identity.
import Foundation
import ProbeKit

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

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

func probe_Foundation_NSArray_c12_same_object_twice_other(_ r: Recorder) {
    let box = Box(4)
    let other = Box(5)
    let a = NSArray(array: [other, box, box, box])
    r.record("count", a.count)
    r.record("index", found(a.index(of: box)))
    r.record("identical", allSame(a, [other, box, box, box]))
}
