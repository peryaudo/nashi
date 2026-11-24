// SPDX-License-Identifier: Apache-2.0
// Boundary: a buffer without a base address.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_buffer_empty(_ r: Recorder) {
    let d = Data(buffer: UnsafeBufferPointer<UInt8>(start: nil, count: 0))
    r.record("count", d.count)
}
