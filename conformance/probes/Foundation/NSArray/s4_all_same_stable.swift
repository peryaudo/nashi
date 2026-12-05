// SPDX-License-Identifier: Apache-2.0
// S4: a comparator answering orderedSame for every pair on 3, 1, 2, with options .stable.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_s4_all_same_stable(_ r: Recorder) {
    let a = nums([3, 1, 2])
    r.record("sorted", intsOf(a.sortedArray(options: .stable, usingComparator: { _, _ in .orderedSame })))
}
