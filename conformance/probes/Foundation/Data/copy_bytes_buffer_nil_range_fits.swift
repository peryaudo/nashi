// SPDX-License-Identifier: Apache-2.0
// copyBytes(to:from:) with a buffer and no range copies everything when it fits.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_nil_range_fits(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var out = [UInt8](repeating: 0xFF, count: 5)
    let n: Int = out.withUnsafeMutableBufferPointer { d.copyBytes(to: $0, from: nil) }
    r.record("copied", n)
    r.record("buffer", out)
}
