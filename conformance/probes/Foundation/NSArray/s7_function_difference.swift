// SPDX-License-Identifier: Apache-2.0
// S7: sortedArray(_:context:) with a function answering the difference of the two intValues on 30, 10, 20.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_s7_function_difference(_ r: Recorder) {
    let a = nums([30, 10, 20])
    let s = a.sortedArray({ x, y, _ in (x as! NSNumber).intValue - (y as! NSNumber).intValue }, context: nil)
    r.record("sorted", intsOf(s))
}
