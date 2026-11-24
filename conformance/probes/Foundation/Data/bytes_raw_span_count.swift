// SPDX-License-Identifier: Apache-2.0
// bytes is a raw span of all bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_bytes_raw_span_count(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let s = d.bytes
    r.record("byteCount", s.byteCount)
    r.record("second", s.unsafeLoad(fromByteOffset: 1, as: UInt8.self))
}
