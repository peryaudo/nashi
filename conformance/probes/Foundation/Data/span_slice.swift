// SPDX-License-Identifier: Apache-2.0
// Interaction: the span of a slice counts from 0 and covers only the slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_span_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let slice = d[2..<5]
    let s = slice.span
    r.record("count", s.count)
    r.record("first", s[0])
}
