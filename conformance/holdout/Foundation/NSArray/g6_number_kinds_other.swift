// SPDX-License-Identifier: Apache-2.0
// G6: contains(_:) and index(of:) on an array made from the Int 0, for 0, 0.0, false, NSNumber(0) and "0".
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

/// A search result, or nil when it is NSNotFound.
private func found(_ i: Int) -> Int? { i == NSNotFound ? nil : i }

func probe_Foundation_NSArray_g6_number_kinds_other(_ r: Recorder) {
    let a = nums([0])
    let candidates: [Any] = [0, 0.0, false, NSNumber(value: 0), "0"]
    r.record("contains", candidates.map { a.contains($0) })
    r.record("index", candidates.map { found(a.index(of: $0)) })
}
