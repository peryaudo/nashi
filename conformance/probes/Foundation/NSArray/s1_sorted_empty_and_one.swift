// SPDX-License-Identifier: Apache-2.0
// S1: sortedArray(comparator:) on an empty array and on one element.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_s1_sorted_empty_and_one(_ r: Recorder) {
    r.record("empty_count", NSArray().sortedArray(comparator: byInt).count)
    r.record("one", intsOf(nums([7]).sortedArray(comparator: byInt)))
}
