// SPDX-License-Identifier: Apache-2.0
// S3: sortedArray(options: [.concurrent, .stable]) on 50 distinct numbers in a fixed scrambled order: the result.
import Foundation
import ProbeKit

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

/// Orders two NSNumber elements by intValue, ascending.
private func byInt(_ x: Any, _ y: Any) -> ComparisonResult {
    let a = (x as! NSNumber).intValue
    let b = (y as! NSNumber).intValue
    return a < b ? .orderedAscending : (a > b ? .orderedDescending : .orderedSame)
}

func probe_Foundation_NSArray_s3_concurrent_stable(_ r: Recorder) {
    let a = NSArray(array: (0..<50).map { ($0 * 17) % 50 + 1 })
    r.record("sorted", intsOf(a.sortedArray(options: [.concurrent, .stable], usingComparator: byInt)))
}
