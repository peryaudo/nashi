// SPDX-License-Identifier: Apache-2.0
// S12: sort(comparator:) on an NSMutableArray of boxes: still the same object holding the very boxes.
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

/// Orders two Box elements by v, ascending.
private func byV(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! Box).v
    let b = (y as! Box).v
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

/// Whether the elements of an NSArray are, in order, the very objects given.
private func allSame(_ a: NSArray, _ objects: [AnyObject]) -> [Bool] {
    (0..<a.count).map { $0 < objects.count && (a.object(at: $0) as AnyObject) === objects[$0] }
}

func probe_Foundation_NSArray_s12_sort_identity(_ r: Recorder) {
    let boxes = [Box(3), Box(1), Box(2)]
    let m = NSMutableArray(array: boxes)
    let before = m
    m.sort(comparator: byV)
    r.record("same_array", before === m)
    r.record("identical", allSame(m, [boxes[1], boxes[2], boxes[0]]))
}
