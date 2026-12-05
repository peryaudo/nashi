// SPDX-License-Identifier: Apache-2.0
// S1: sortedArray(comparator:) on 8, -2, 5, 0 comparing intValue ascending, and the receiver afterwards.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_s1_sorted_ascending_other(_ r: Recorder) {
    let a = nums([8, -2, 5, 0])
    let s = a.sortedArray(comparator: byInt)
    r.record("sorted", intsOf(s))
    r.record("receiver", ints(a))
}
