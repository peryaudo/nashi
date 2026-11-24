// SPDX-License-Identifier: Apache-2.0
// intersection with a range cuts the receiver's ranges at its bounds.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersection_clips_ranges(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.intersection(IndexSet(integersIn: 3..<9)).rangeView.map { [$0.lowerBound, $0.upperBound] })
}
