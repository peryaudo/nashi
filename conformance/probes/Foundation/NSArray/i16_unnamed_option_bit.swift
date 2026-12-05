// SPDX-License-Identifier: Apache-2.0
// I16: binary search for 3 with an option bit no constant names (1 << 20). May end the process.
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

func probe_Foundation_NSArray_i16_unnamed_option_bit(_ r: Recorder) {
    let a = nums([1, 3, 5, 5, 5, 7, 9])
    let i = a.index(of: 3, inSortedRange: NSRange(location: 0, length: 7), options: NSBinarySearchingOptions(rawValue: 1 << 20), usingComparator: byInt)
    r.record("not_found", i == NSNotFound)
    r.record("index", found(i))
}
