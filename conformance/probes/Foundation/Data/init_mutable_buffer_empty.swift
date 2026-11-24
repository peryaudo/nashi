// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty mutable buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_mutable_buffer_empty(_ r: Recorder) {
    let d = Data(buffer: UnsafeMutableBufferPointer<UInt8>(start: nil, count: 0))
    r.record("count", d.count)
}
