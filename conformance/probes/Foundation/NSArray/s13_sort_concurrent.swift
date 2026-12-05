// SPDX-License-Identifier: Apache-2.0
// S13: sort(options: .concurrent) on the 50 scrambled numbers: the contents.
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as an integer or nil.
private func ints(_ a: NSArray) -> [Int?] { (0..<a.count).map { (a.object(at: $0) as? NSNumber)?.intValue } }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_s13_sort_concurrent(_ r: Recorder) {
    let m = NSMutableArray(array: (0..<50).map { ($0 * 17) % 50 + 1 })
    m.sort(options: .concurrent, usingComparator: byInt)
    r.record("contents", ints(m))
}
