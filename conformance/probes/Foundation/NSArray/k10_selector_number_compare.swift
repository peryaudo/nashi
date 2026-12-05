// SPDX-License-Identifier: Apache-2.0
// K10: #selector(NSNumber.compare(_:)) accepted by sortedArray(using:): the result.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_k10_selector_number_compare(_ r: Recorder) {
    let a = nums([3, 1, 2])
    r.record("sorted", intsOf(a.sortedArray(using: #selector(NSNumber.compare(_:)))))
}
