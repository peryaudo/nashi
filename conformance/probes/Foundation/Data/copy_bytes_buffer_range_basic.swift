// SPDX-License-Identifier: Apache-2.0
// With a range that fits, the range's bytes are copied and counted.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_range_basic(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var out = [UInt8](repeating: 0xFF, count: 4)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: 1..<4) }
    r.record("copied", n)
    r.record("buffer", out)
}
