// SPDX-License-Identifier: Apache-2.0
// X6: 9, 1, 5, 3, 7 after sort(comparator:), then the binary search for 5 and, with .insertionIndex, for 4.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_x6_sort_then_search(_ r: Recorder) {
    let m = mnums([9, 1, 5, 3, 7])
    m.sort(comparator: byInt)
    let range = NSRange(location: 0, length: m.count)
    r.record("sorted", ints(m))
    r.record("five", found(m.index(of: 5, inSortedRange: range, options: [], usingComparator: byInt)))
    r.record("four_insertion", found(m.index(of: 4, inSortedRange: range, options: .insertionIndex, usingComparator: byInt)))
}
