// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty Data copies nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_empty_data(_ r: Recorder) {
    let d = Data()
    var out = [UInt8](repeating: 0xFF, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("buffer", out)
}
