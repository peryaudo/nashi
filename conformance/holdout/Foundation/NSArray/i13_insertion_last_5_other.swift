// SPDX-License-Identifier: Apache-2.0
// I13: binary search with [.insertionIndex, .lastEqual] for 2 on 1, 2, 2, 8: the last equal index or the place after it.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_i13_insertion_last_5_other(_ r: Recorder) {
    let a = nums([1, 2, 2, 8])
    let i = a.index(of: 2, inSortedRange: NSRange(location: 0, length: 4), options: [.insertionIndex, .lastEqual], usingComparator: byInt)
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
