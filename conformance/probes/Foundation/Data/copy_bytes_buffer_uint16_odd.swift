// SPDX-License-Identifier: Apache-2.0
// Three bytes into a buffer of two UInt16: the count returned and the bytes written.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_uint16_odd(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var out = [UInt16](repeating: 0, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("values", out.map { UInt16(littleEndian: $0) })
}
