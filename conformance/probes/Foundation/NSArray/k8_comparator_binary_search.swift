// SPDX-License-Identifier: Apache-2.0
// K8: a value of type Comparator handed to the binary search: the index found.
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

func probe_Foundation_NSArray_k8_comparator_binary_search(_ r: Recorder) {
    let c: Comparator = { x, y in byInt(x, y) }
    let a = nums([1, 3, 5])
    let i = a.index(of: 3, inSortedRange: NSRange(location: 0, length: 3), options: [], usingComparator: c)
    r.record("index", found(i))
}
