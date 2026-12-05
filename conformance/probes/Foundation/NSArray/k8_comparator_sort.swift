// SPDX-License-Identifier: Apache-2.0
// K8: a value of type Comparator handed to sort(comparator:): the contents afterwards.
import Foundation
import ProbeKit

/// An NSMutableArray made with init(array:) from Swift integers.
private func mnums(_ v: [Int]) -> NSMutableArray { NSMutableArray(array: v) }

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_k8_comparator_sort(_ r: Recorder) {
    let c: Comparator = { x, y in byInt(x, y) }
    let m = mnums([3, 1, 2])
    m.sort(comparator: c)
    r.record("contents", ints(m))
}
