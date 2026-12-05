// SPDX-License-Identifier: Apache-2.0
// S12: sort(comparator:) on an empty array and on one element.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_s12_sort_empty_and_one(_ r: Recorder) {
    let e = NSMutableArray()
    e.sort(comparator: byInt)
    r.record("empty_count", e.count)
    let o = mnums([7])
    o.sort(comparator: byInt)
    r.record("one", ints(o))
}
