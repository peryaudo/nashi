// SPDX-License-Identifier: Apache-2.0
// Boundary: the span of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_span_empty(_ r: Recorder) {
    let d = Data()
    let s = d.span
    r.record("count", s.count)
    r.record("isEmpty", s.isEmpty)
}
