// SPDX-License-Identifier: Apache-2.0
// S13: sort(options: .stable) on six boxes of v 2, 1, 2, 1, 1, 2 with tags 0 to 5: the tags.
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

func probe_Foundation_NSArray_s13_sort_stable_other(_ r: Recorder) {
    let m = NSMutableArray(array: [2, 1, 2, 1, 1, 2].enumerated().map { Box($0.element, tag: $0.offset) })
    m.sort(options: .stable, usingComparator: byV)
    r.record("tags", tags(m as! [Any]))
}
