// SPDX-License-Identifier: Apache-2.0
// S4: a comparator answering orderedSame for every pair on 9, 4, 6, 1, with .stable.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// The elements of a Swift array of Any, each as an integer or nil.
private func intsOf(_ a: [Any]) -> [Int?] { a.map { ($0 as? NSNumber)?.intValue } }

func probe_Foundation_NSArray_s4_all_same_stable_other(_ r: Recorder) {
    let a = nums([9, 4, 6, 1])
    r.record("sorted", intsOf(a.sortedArray(options: .stable, usingComparator: { _, _ in .orderedSame })))
}
