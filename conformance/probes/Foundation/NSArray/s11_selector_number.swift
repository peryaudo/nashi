// SPDX-License-Identifier: Apache-2.0
// S11: sortedArray(using: #selector(NSNumber.compare(_:))) on 3, 1, 2.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_s11_selector_number(_ r: Recorder) {
    r.record("sorted", intsOf(nums([3, 1, 2]).sortedArray(using: #selector(NSNumber.compare(_:)))))
}
