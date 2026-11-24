// SPDX-License-Identifier: Apache-2.0
// Interaction: loading a wider value from the raw span.
import Foundation
import ProbeKit

func probe_Foundation_Data_bytes_raw_span_load_uint16(_ r: Recorder) {
    let d = Data([0x34, 0x12, 0x78, 0x56])
    let s = d.bytes
    r.record("value", UInt16(littleEndian: s.unsafeLoadUnaligned(fromByteOffset: 2, as: UInt16.self)))
}
