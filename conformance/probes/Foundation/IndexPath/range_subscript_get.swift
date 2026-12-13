// SPDX-License-Identifier: Apache-2.0
// range subscript read.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_range_subscript_get(_ r: Recorder) {
    let p: IndexPath = [1, 2, 3, 4]
    let ranges: [Range<Int>] = [0..<0, 1..<3, 2..<4, 4..<4]
    r.record("slices", ranges.map { Array(p[$0]) })
}
