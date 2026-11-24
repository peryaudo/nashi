// SPDX-License-Identifier: Apache-2.0
// Three bytes into a buffer of one UInt32: the count returned and the bytes written.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_uint32_partial(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var out = [UInt32](repeating: 0, count: 1)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("value", UInt32(littleEndian: out[0]))
}
