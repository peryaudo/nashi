// SPDX-License-Identifier: Apache-2.0
// I14: binary search on an empty array with the range (0, 0) and .insertionIndex.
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

func probe_Foundation_NSArray_i14_empty_array_insertion(_ r: Recorder) {
    let a = nums([])
    let i = a.index(of: 5, inSortedRange: NSRange(location: 0, length: 0), options: .insertionIndex, usingComparator: byInt)
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
