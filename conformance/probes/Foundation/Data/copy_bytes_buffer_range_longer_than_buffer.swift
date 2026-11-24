// SPDX-License-Identifier: Apache-2.0
// A range longer than the buffer: only the first bytes that fit are copied.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_range_longer_than_buffer(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var out = [UInt8](repeating: 0xFF, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: 1..<6) }
    r.record("copied", n)
    r.record("buffer", out)
}
