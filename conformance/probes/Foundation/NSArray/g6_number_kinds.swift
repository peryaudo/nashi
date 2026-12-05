// SPDX-License-Identifier: Apache-2.0
// G6: contains(_:) and index(of:) on an array made from the Int 1, for 1, 1.0, true, NSNumber(1) and "1".
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_g6_number_kinds(_ r: Recorder) {
    let a = nums([1])
    let candidates: [Any] = [1, 1.0, true, NSNumber(value: 1), "1"]
    r.record("contains", candidates.map { a.contains($0) })
    r.record("index", candidates.map { found(a.index(of: $0)) })
}
