// SPDX-License-Identifier: Apache-2.0
// Boundary: the raw span of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_bytes_raw_span_empty(_ r: Recorder) {
    let d = Data()
    let s = d.bytes
    r.record("byteCount", s.byteCount)
    r.record("isEmpty", s.isEmpty)
}
