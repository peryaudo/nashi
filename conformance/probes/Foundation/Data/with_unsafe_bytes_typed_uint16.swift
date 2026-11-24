// SPDX-License-Identifier: Apache-2.0
// The deprecated withUnsafeBytes with a pointer to a wider type.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_typed_uint16(_ r: Recorder) {
    let d = Data([0x34, 0x12, 0x78, 0x56])
    let v: [UInt16] = d.withUnsafeBytes { (p: UnsafePointer<UInt16>) in [UInt16(littleEndian: p[0]), UInt16(littleEndian: p[1])] }
    r.record("values", v)
}
