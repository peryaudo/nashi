// SPDX-License-Identifier: Apache-2.0
// Interaction: loading a UInt32 from the raw bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_load_uint32(_ r: Recorder) {
    let d = Data([0x78, 0x56, 0x34, 0x12])
    let v: UInt32 = d.withUnsafeBytes { (b: UnsafeRawBufferPointer) in b.loadUnaligned(as: UInt32.self) }
    r.record("littleEndianValue", UInt32(littleEndian: v))
}
