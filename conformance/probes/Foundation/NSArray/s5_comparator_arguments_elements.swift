// SPDX-License-Identifier: Apache-2.0
// S5: whether every argument the comparator of sortedArray(comparator:) receives is an element of the array, on boxes.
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

func probe_Foundation_NSArray_s5_comparator_arguments_elements(_ r: Recorder) {
    let boxes = [Box(3), Box(1), Box(2), Box(5), Box(4)]
    let a = NSArray(array: boxes)
    var all = true
    _ = a.sortedArray(comparator: { x, y in
        if !boxes.contains(where: { $0 === (x as AnyObject) }) || !boxes.contains(where: { $0 === (y as AnyObject) }) { all = false }
        return byV(x, y)
    })
    r.record("all_elements", all)
}
