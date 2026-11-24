// SPDX-License-Identifier: Apache-2.0
// remove(integersIn:) inside one range splits it.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_range_splits(_ r: Recorder) {
    var s = IndexSet(integersIn: 0..<10)
    s.remove(integersIn: 3..<6)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
