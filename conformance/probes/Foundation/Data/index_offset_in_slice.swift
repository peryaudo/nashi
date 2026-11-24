// SPDX-License-Identifier: Apache-2.0
// Interaction: index(_:offsetBy:) and distance(from:to:) on a slice count from its own start.
import Foundation
import ProbeKit

func probe_Foundation_Data_index_offset_in_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[2...]
    r.record("offsetBy2", s.index(s.startIndex, offsetBy: 2))
    r.record("distance", s.distance(from: s.startIndex, to: s.endIndex))
}
