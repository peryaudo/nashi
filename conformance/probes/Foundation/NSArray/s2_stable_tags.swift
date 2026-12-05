// SPDX-License-Identifier: Apache-2.0
// S2: sortedArray(options: .stable) on eight boxes of v 1 or 2 alternating, tags 0 to 7: the tags in order.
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

/// The tags of the Box elements of an array, in its order.
private func tags(_ a: [Any]) -> [Int?] { a.map { ($0 as? Box)?.tag } }

func probe_Foundation_NSArray_s2_stable_tags(_ r: Recorder) {
    let boxes = (0..<8).map { Box($0 % 2 == 0 ? 1 : 2, tag: $0) }
    let s = NSArray(array: boxes).sortedArray(options: .stable, usingComparator: byV)
    r.record("tags", tags(s))
}
