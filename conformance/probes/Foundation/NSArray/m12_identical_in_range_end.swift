// SPDX-License-Identifier: Apache-2.0
// M12: removeObject(identicalTo:in:) of x1 on x1, x2, x1, the boxes equal and distinct: (2, 1), the range ending at the count.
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

func probe_Foundation_NSArray_m12_identical_in_range_end(_ r: Recorder) {
    let x1 = Box(1)
    let x2 = Box(1)
    let m = NSMutableArray(array: [x1, x2, x1])
    m.removeObject(identicalTo: x1, in: NSRange(location: 2, length: 1))
    r.record("count", m.count)
    r.record("identical", allSame(m, [x1, x2]))
}
