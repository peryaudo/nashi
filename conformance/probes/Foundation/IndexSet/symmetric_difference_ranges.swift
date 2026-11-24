// SPDX-License-Identifier: Apache-2.0
// symmetricDifference of overlapping ranges leaves the two ends.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_symmetric_difference_ranges(_ r: Recorder) {
    let a = IndexSet(integersIn: 0..<10)
    let b = IndexSet(integersIn: 5..<15)
    r.record("ranges", a.symmetricDifference(b).rangeView.map { [$0.lowerBound, $0.upperBound] })
}
