// SPDX-License-Identifier: Apache-2.0
// S12: sort(comparator:) on an NSMutableArray of 5, 9, -3, 0: the contents afterwards.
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

func probe_Foundation_NSArray_s12_sort_comparator_other(_ r: Recorder) {
    let m = mnums([5, 9, -3, 0])
    m.sort(comparator: byInt)
    r.record("contents", ints(m))
}
