// SPDX-License-Identifier: Apache-2.0
// K11: sortedArray(comparator:) bound to a constant of type [Any]: its count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_k11_sortedArray_type(_ r: Recorder) {
    let x: [Any] = nums([2, 1]).sortedArray(comparator: byInt)
    r.record("count", x.count)
}
