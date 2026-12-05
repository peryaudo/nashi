// SPDX-License-Identifier: Apache-2.0
// K8: a value of type Comparator, descending, handed to sortedArray(comparator:): the result.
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

func probe_Foundation_NSArray_k8_comparator_sortedArray_other(_ r: Recorder) {
    let c: Comparator = { x, y in byInt(y, x) }
    let a = nums([4, 9, 6, 1])
    r.record("sorted", intsOf(a.sortedArray(comparator: c)))
}
