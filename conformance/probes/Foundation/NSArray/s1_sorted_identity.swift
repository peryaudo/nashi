// SPDX-License-Identifier: Apache-2.0
// S1: sortedArray(comparator:) on boxes: whether every element of the result is one of the very boxes.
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

/// Whether the elements of a Swift array of Any are, in order, the very objects given.
private func allSameOf(_ a: [Any], _ objects: [AnyObject]) -> [Bool] {
    a.indices.map { $0 < objects.count && (a[$0] as AnyObject) === objects[$0] }
}

func probe_Foundation_NSArray_s1_sorted_identity(_ r: Recorder) {
    let boxes = [Box(3), Box(1), Box(2)]
    let s = NSArray(array: boxes).sortedArray(comparator: byV)
    r.record("identical", allSameOf(s, [boxes[1], boxes[2], boxes[0]]))
}
