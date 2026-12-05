// SPDX-License-Identifier: Apache-2.0
// K10: a closure literal capturing nothing as the function of sortedArray(_:context:) with a nil context: the result.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k10_function_nil_context(_ r: Recorder) {
    let a = nums([3, 1, 2])
    let s = a.sortedArray({ x, y, _ in
        (x as! NSNumber).intValue - (y as! NSNumber).intValue
    }, context: nil)
    r.record("sorted", intsOf(s))
}
