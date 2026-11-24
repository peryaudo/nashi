// SPDX-License-Identifier: Apache-2.0
// The deprecated withUnsafeBytes with a pointer to UInt32.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_typed_uint32(_ r: Recorder) {
    let d = Data([1, 0, 0, 0, 2, 0, 0, 0])
    let v: [UInt32] = d.withUnsafeBytes { (p: UnsafePointer<UInt32>) in [UInt32(littleEndian: p[0]), UInt32(littleEndian: p[1])] }
    r.record("values", v)
}
