// SPDX-License-Identifier: Apache-2.0
// I15: in the binary search for a box that is not an element, whether the searched box is always the first or always the second argument of the comparator.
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

func probe_Foundation_NSArray_i15_comparator_arguments(_ r: Recorder) {
    let a = NSArray(array: [Box(1), Box(3), Box(5), Box(7), Box(9)])
    let probe = Box(4)
    var first = true
    var second = true
    var exactlyOne = true
    let i = a.index(of: probe, inSortedRange: NSRange(location: 0, length: 5), options: [], usingComparator: { x, y in
        let xs = (x as AnyObject) === probe
        let ys = (y as AnyObject) === probe
        if !xs { first = false }
        if !ys { second = false }
        if xs == ys { exactlyOne = false }
        return byV(x, y)
    })
    r.record("not_found", i == NSNotFound)
    r.record("always_first", first)
    r.record("always_second", second)
    r.record("exactly_one", exactlyOne)
}
