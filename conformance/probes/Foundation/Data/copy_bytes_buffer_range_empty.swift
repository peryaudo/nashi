// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty range returns 0 and copies nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_range_empty(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var out = [UInt8](repeating: 0xFF, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: 2..<2) }
    r.record("copied", n)
    r.record("buffer", out)
}
