// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty buffer appends nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_buffer_empty(_ r: Recorder) {
    var d = Data([1, 2])
    d.append(UnsafeBufferPointer<UInt8>(start: nil, count: 0))
    r.record("bytes", Array(d))
}
