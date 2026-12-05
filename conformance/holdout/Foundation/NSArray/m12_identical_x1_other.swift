// SPDX-License-Identifier: Apache-2.0
// M12: removeObject(identicalTo: y2) on y1, y2, y2, y3, the boxes equal and distinct.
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

func probe_Foundation_NSArray_m12_identical_x1_other(_ r: Recorder) {
    let y1 = Box(4)
    let y2 = Box(4)
    let y3 = Box(4)
    let m = NSMutableArray(array: [y1, y2, y2, y3])
    m.removeObject(identicalTo: y2)
    r.record("count", m.count)
    r.record("identical", allSame(m, [y1, y3]))
}
