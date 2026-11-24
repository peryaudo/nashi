// SPDX-License-Identifier: Apache-2.0
// The deprecated withUnsafeBytes with a byte pointer reads the bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_typed_uint8(_ r: Recorder) {
    let d = Data([5, 6, 7])
    let v: [UInt8] = d.withUnsafeBytes { (p: UnsafePointer<UInt8>) in [p[0], p[1], p[2]] }
    r.record("bytes", v)
}
