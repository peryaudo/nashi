// SPDX-License-Identifier: Apache-2.0
// A range in the indexes of a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_slice_range(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[3...]
    var out = [UInt8](repeating: 0xFF, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { s.copyBytes(to: $0, from: 3..<5) }
    r.record("copied", n)
    r.record("buffer", out)
}
