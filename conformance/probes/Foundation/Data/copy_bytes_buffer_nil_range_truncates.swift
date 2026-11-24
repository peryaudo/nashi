// SPDX-License-Identifier: Apache-2.0
// With no range, as much as fits into the buffer is copied.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_nil_range_truncates(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var out = [UInt8](repeating: 0xFF, count: 2)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("buffer", out)
}
