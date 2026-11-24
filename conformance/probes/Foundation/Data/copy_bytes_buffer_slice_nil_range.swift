// SPDX-License-Identifier: Apache-2.0
// Interaction: with no range, a slice copies its own bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_slice_nil_range(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    var out = [UInt8](repeating: 0xFF, count: 4)
    let n: Int = out.withUnsafeMutableBufferPointer { d[2..<5].copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("buffer", out)
}
