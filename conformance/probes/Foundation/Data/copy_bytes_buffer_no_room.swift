// SPDX-License-Identifier: Apache-2.0
// Boundary: a buffer without a base address returns 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_bytes_buffer_no_room(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let n: Int = d.copyBytes(to: UnsafeMutableBufferPointer<UInt16>(start: nil, count: 0), from: nil)
    r.record("copied", n)
}
