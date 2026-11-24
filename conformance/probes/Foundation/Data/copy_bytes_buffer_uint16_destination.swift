// SPDX-License-Identifier: Apache-2.0
// The room of the buffer is its count times the element's stride.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_uint16_destination(_ r: Recorder) {
    let d = Data([1, 0, 2, 0, 3, 0])
    var out = [UInt16](repeating: 0xFFFF, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("values", out.map { UInt16(littleEndian: $0) })
}
