// SPDX-License-Identifier: Apache-2.0
// The raw span of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_bytes_raw_span_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let slice = d[3...]
    let s = slice.bytes
    r.record("byteCount", s.byteCount)
    r.record("first", s.unsafeLoad(fromByteOffset: 0, as: UInt8.self))
}
