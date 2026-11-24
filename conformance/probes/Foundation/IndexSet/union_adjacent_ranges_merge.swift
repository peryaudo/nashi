// SPDX-License-Identifier: Apache-2.0
// union joins ranges that touch into one range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_union_adjacent_ranges_merge(_ r: Recorder) {
    let a = IndexSet(integersIn: 1..<4)
    let b = IndexSet(integersIn: 4..<8)
    r.record("ranges", a.union(b).rangeView.map { [$0.lowerBound, $0.upperBound] })
}
