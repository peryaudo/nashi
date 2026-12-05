// SPDX-License-Identifier: Apache-2.0
// I12: binary search for 8 with .firstEqual on 1, 2, 8, 8, 9.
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

func probe_Foundation_NSArray_i12_find_5_first_other(_ r: Recorder) {
    let a = nums([1, 2, 8, 8, 9])
    let i = a.index(of: 8, inSortedRange: NSRange(location: 0, length: 5), options: .firstEqual, usingComparator: byInt)
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
