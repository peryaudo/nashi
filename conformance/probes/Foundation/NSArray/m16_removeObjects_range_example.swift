// SPDX-License-Identifier: Apache-2.0
// M16: the example of D63: four boxes entered as told, then the range (1, 2) removed: the tags left.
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

/// The tags of the Box elements of an array, in its order.
private func tags(_ a: [Any]) -> [Int?] { a.map { ($0 as? Box)?.tag } }

func probe_Foundation_NSArray_m16_removeObjects_range_example(_ r: Recorder) {
    let m = NSMutableArray()
    m.add(Box(1, tag: 1))
    m.insert(Box(2, tag: 2), at: 0)
    m.insert(Box(3, tag: 3), at: 1)
    m.add(Box(4, tag: 4))
    m.removeObjects(in: NSRange(location: 1, length: 2))
    r.record("tags", tags(m as! [Any]))
}
